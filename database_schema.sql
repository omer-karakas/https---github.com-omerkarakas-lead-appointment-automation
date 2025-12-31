-- =====================================================
-- Lead Management System - PostgreSQL Database Schema
-- =====================================================
-- Version: 1.0
-- Created: 2025-12-31
-- Purpose: AI-powered lead and appointment management
-- =====================================================

-- Drop tables if exist (for clean reinstall)
DROP TABLE IF EXISTS conversations CASCADE;
DROP TABLE IF EXISTS appointments CASCADE;
DROP TABLE IF EXISTS leads CASCADE;

-- =====================================================
-- LEADS TABLE
-- =====================================================
-- Stores all incoming leads from various sources
-- =====================================================

CREATE TABLE leads (
    -- Primary Key
    id SERIAL PRIMARY KEY,
    
    -- External IDs
    facebook_lead_id VARCHAR(255) UNIQUE,
    google_lead_id VARCHAR(255) UNIQUE,
    
    -- Contact Information
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(255),
    
    -- Lead Source Tracking
    source VARCHAR(50) NOT NULL, -- 'facebook_ads', 'google_ads', 'website', 'referral', 'manual'
    campaign_id VARCHAR(255),
    campaign_name VARCHAR(255),
    ad_set_id VARCHAR(255),
    ad_set_name VARCHAR(255),
    ad_id VARCHAR(255),
    ad_name VARCHAR(255),
    utm_source VARCHAR(100),
    utm_medium VARCHAR(100),
    utm_campaign VARCHAR(255),
    utm_content VARCHAR(255),
    
    -- Lead Information
    business_type VARCHAR(100),
    interested_service VARCHAR(255),
    budget_range VARCHAR(50),
    company_name VARCHAR(255),
    industry VARCHAR(100),
    employee_count VARCHAR(50),
    website_url VARCHAR(500),
    location VARCHAR(255),
    custom_fields JSONB, -- Extra custom fields as JSON
    
    -- Lead Status & Scoring
    status VARCHAR(50) DEFAULT 'new', -- 'new', 'contacted', 'interested', 'qualified', 'appointment_set', 'completed', 'not_interested', 'invalid'
    lead_score INTEGER DEFAULT 0 CHECK (lead_score >= 0 AND lead_score <= 100), -- AI-powered lead scoring 0-100
    qualification_status VARCHAR(50) DEFAULT 'unqualified', -- 'unqualified', 'qualified', 'disqualified'
    priority VARCHAR(20) DEFAULT 'medium', -- 'low', 'medium', 'high', 'urgent'
    
    -- Communication Tracking
    last_contact_date TIMESTAMP,
    last_contact_channel VARCHAR(50), -- 'whatsapp', 'sms', 'email', 'phone'
    next_follow_up_date TIMESTAMP,
    total_messages_sent INTEGER DEFAULT 0,
    total_messages_received INTEGER DEFAULT 0,
    average_response_time_minutes INTEGER,
    
    -- AI Interaction Data
    ai_conversation_status VARCHAR(50) DEFAULT 'not_started', -- 'not_started', 'in_progress', 'completed', 'failed'
    ai_last_intent VARCHAR(100), -- 'booking', 'information', 'objection', 'not_interested'
    ai_sentiment VARCHAR(20), -- 'positive', 'neutral', 'negative'
    ai_objections TEXT[], -- Array of detected objections
    ai_interests TEXT[], -- Array of detected interests
    
    -- Appointment Information
    has_appointment BOOLEAN DEFAULT false,
    appointment_count INTEGER DEFAULT 0,
    last_appointment_date TIMESTAMP,
    
    -- Conversion Tracking
    converted_to_customer BOOLEAN DEFAULT false,
    conversion_date TIMESTAMP,
    conversion_value DECIMAL(10,2),
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_activity_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    assigned_to VARCHAR(255), -- Team member if applicable
    tags TEXT[], -- Array of tags for categorization
    notes TEXT,
    
    -- Soft Delete
    is_active BOOLEAN DEFAULT true,
    deleted_at TIMESTAMP
);

-- Indexes for performance
CREATE INDEX idx_leads_phone ON leads(phone);
CREATE INDEX idx_leads_email ON leads(email);
CREATE INDEX idx_leads_status ON leads(status);
CREATE INDEX idx_leads_source ON leads(source);
CREATE INDEX idx_leads_created_at ON leads(created_at);
CREATE INDEX idx_leads_last_contact_date ON leads(last_contact_date);
CREATE INDEX idx_leads_next_follow_up ON leads(next_follow_up_date);
CREATE INDEX idx_leads_lead_score ON leads(lead_score);
CREATE INDEX idx_leads_is_active ON leads(is_active);
CREATE INDEX idx_leads_facebook_id ON leads(facebook_lead_id) WHERE facebook_lead_id IS NOT NULL;

-- Full text search on name and notes
CREATE INDEX idx_leads_fulltext ON leads USING gin(to_tsvector('turkish', full_name || ' ' || COALESCE(notes, '')));

-- =====================================================
-- CONVERSATIONS TABLE
-- =====================================================
-- Stores all message exchanges with leads
-- =====================================================

CREATE TABLE conversations (
    -- Primary Key
    id SERIAL PRIMARY KEY,
    
    -- Foreign Key
    lead_id INTEGER NOT NULL REFERENCES leads(id) ON DELETE CASCADE,
    
    -- Message Information
    message_type VARCHAR(20) NOT NULL, -- 'outgoing', 'incoming'
    channel VARCHAR(50) DEFAULT 'whatsapp', -- 'whatsapp', 'sms', 'email', 'phone', 'system'
    message_content TEXT NOT NULL,
    message_format VARCHAR(20) DEFAULT 'text', -- 'text', 'image', 'audio', 'video', 'document'
    
    -- AI Information
    is_ai_generated BOOLEAN DEFAULT false,
    ai_model VARCHAR(50), -- 'gpt-4', 'gpt-3.5-turbo', etc.
    ai_prompt_tokens INTEGER,
    ai_completion_tokens INTEGER,
    ai_total_cost DECIMAL(10,6),
    ai_intent VARCHAR(100), -- Detected intent from message
    ai_sentiment VARCHAR(20), -- 'positive', 'neutral', 'negative'
    ai_confidence_score DECIMAL(3,2), -- 0.00 to 1.00
    
    -- Message Metadata
    message_metadata JSONB, -- WhatsApp message ID, delivery status, timestamps, etc.
    external_message_id VARCHAR(255), -- WhatsApp/Twilio message ID
    delivery_status VARCHAR(50), -- 'sent', 'delivered', 'read', 'failed'
    delivered_at TIMESTAMP,
    read_at TIMESTAMP,
    
    -- Media Attachments
    has_attachment BOOLEAN DEFAULT false,
    attachment_url TEXT,
    attachment_type VARCHAR(50),
    attachment_size INTEGER, -- in bytes
    
    -- Context
    replied_to_message_id INTEGER REFERENCES conversations(id),
    conversation_thread_id VARCHAR(255), -- Group related messages
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    sent_at TIMESTAMP,
    
    -- Error Tracking
    is_error BOOLEAN DEFAULT false,
    error_message TEXT
);

-- Indexes
CREATE INDEX idx_conversations_lead_id ON conversations(lead_id);
CREATE INDEX idx_conversations_created_at ON conversations(created_at);
CREATE INDEX idx_conversations_message_type ON conversations(message_type);
CREATE INDEX idx_conversations_channel ON conversations(channel);
CREATE INDEX idx_conversations_thread ON conversations(conversation_thread_id);
CREATE INDEX idx_conversations_external_id ON conversations(external_message_id);

-- =====================================================
-- APPOINTMENTS TABLE
-- =====================================================
-- Stores all scheduled appointments
-- =====================================================

CREATE TABLE appointments (
    -- Primary Key
    id SERIAL PRIMARY KEY,
    
    -- Foreign Keys
    lead_id INTEGER NOT NULL REFERENCES leads(id) ON DELETE CASCADE,
    
    -- Cal.com Integration
    calcom_booking_id VARCHAR(255) UNIQUE NOT NULL,
    calcom_event_type_id VARCHAR(255),
    calcom_event_type_name VARCHAR(255),
    calcom_uid VARCHAR(255) UNIQUE,
    
    -- Appointment Details
    appointment_date TIMESTAMP NOT NULL,
    appointment_end_date TIMESTAMP,
    duration_minutes INTEGER NOT NULL,
    timezone VARCHAR(50) DEFAULT 'Europe/Istanbul',
    
    -- Location & Meeting Info
    location_type VARCHAR(50), -- 'zoom', 'google_meet', 'phone', 'office', 'customer_location'
    location_value VARCHAR(255), -- Address or meeting link
    meeting_url TEXT,
    meeting_password VARCHAR(100),
    phone_number VARCHAR(20),
    
    -- Attendees
    attendee_name VARCHAR(255),
    attendee_email VARCHAR(255),
    attendee_phone VARCHAR(20),
    attendee_notes TEXT,
    additional_attendees JSONB, -- Array of additional participants
    
    -- Status
    status VARCHAR(50) DEFAULT 'scheduled', -- 'scheduled', 'confirmed', 'in_progress', 'completed', 'cancelled', 'no_show', 'rescheduled'
    confirmation_status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'confirmed', 'declined'
    payment_status VARCHAR(50) DEFAULT 'not_required', -- 'not_required', 'pending', 'paid', 'refunded'
    
    -- Reminders
    reminder_24h_sent BOOLEAN DEFAULT false,
    reminder_24h_sent_at TIMESTAMP,
    reminder_1h_sent BOOLEAN DEFAULT false,
    reminder_1h_sent_at TIMESTAMP,
    custom_reminders JSONB, -- Custom reminder settings
    
    -- Cancellation
    cancelled_at TIMESTAMP,
    cancelled_by VARCHAR(50), -- 'lead', 'business', 'system'
    cancellation_reason TEXT,
    no_show_reason TEXT,
    
    -- Rescheduling
    is_rescheduled BOOLEAN DEFAULT false,
    rescheduled_from_appointment_id INTEGER REFERENCES appointments(id),
    rescheduled_to_appointment_id INTEGER REFERENCES appointments(id),
    reschedule_count INTEGER DEFAULT 0,
    
    -- Meeting Notes & Outcomes
    pre_meeting_notes TEXT, -- Notes before meeting
    meeting_notes TEXT, -- Notes during/after meeting
    outcome VARCHAR(50), -- 'successful', 'needs_follow_up', 'not_qualified', 'converted'
    follow_up_required BOOLEAN DEFAULT false,
    follow_up_date TIMESTAMP,
    
    -- Custom Fields
    custom_fields JSONB,
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(255), -- User who created
    assigned_to VARCHAR(255), -- Team member assigned
    
    -- Integration Data
    integration_data JSONB, -- Cal.com raw response and other integration data
    
    -- Soft Delete
    is_active BOOLEAN DEFAULT true,
    deleted_at TIMESTAMP
);

-- Indexes
CREATE INDEX idx_appointments_lead_id ON appointments(lead_id);
CREATE INDEX idx_appointments_date ON appointments(appointment_date);
CREATE INDEX idx_appointments_end_date ON appointments(appointment_end_date);
CREATE INDEX idx_appointments_status ON appointments(status);
CREATE INDEX idx_appointments_calcom_id ON appointments(calcom_booking_id);
CREATE INDEX idx_appointments_created_at ON appointments(created_at);
CREATE INDEX idx_appointments_is_active ON appointments(is_active);
CREATE INDEX idx_appointments_upcoming ON appointments(appointment_date) WHERE status IN ('scheduled', 'confirmed') AND is_active = true;

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Auto-update updated_at timestamp for leads
CREATE OR REPLACE FUNCTION update_leads_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_leads_updated_at
    BEFORE UPDATE ON leads
    FOR EACH ROW
    EXECUTE FUNCTION update_leads_updated_at();

-- Auto-update updated_at timestamp for appointments
CREATE OR REPLACE FUNCTION update_appointments_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_appointments_updated_at
    BEFORE UPDATE ON appointments
    FOR EACH ROW
    EXECUTE FUNCTION update_appointments_updated_at();

-- Update lead's last_activity_at when conversation is added
CREATE OR REPLACE FUNCTION update_lead_last_activity()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE leads 
    SET last_activity_at = CURRENT_TIMESTAMP,
        total_messages_sent = CASE WHEN NEW.message_type = 'outgoing' THEN total_messages_sent + 1 ELSE total_messages_sent END,
        total_messages_received = CASE WHEN NEW.message_type = 'incoming' THEN total_messages_received + 1 ELSE total_messages_received END,
        last_contact_date = CASE WHEN NEW.message_type = 'outgoing' THEN CURRENT_TIMESTAMP ELSE last_contact_date END,
        last_contact_channel = NEW.channel
    WHERE id = NEW.lead_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_lead_activity
    AFTER INSERT ON conversations
    FOR EACH ROW
    EXECUTE FUNCTION update_lead_last_activity();

-- Update lead appointment info when appointment is created
CREATE OR REPLACE FUNCTION update_lead_appointment_info()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE leads 
    SET has_appointment = true,
        appointment_count = appointment_count + 1,
        last_appointment_date = NEW.appointment_date,
        status = CASE WHEN status = 'new' OR status = 'contacted' THEN 'appointment_set' ELSE status END
    WHERE id = NEW.lead_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_lead_appointment
    AFTER INSERT ON appointments
    FOR EACH ROW
    EXECUTE FUNCTION update_lead_appointment_info();

-- =====================================================
-- VIEWS
-- =====================================================

-- Active leads with recent activity
CREATE OR REPLACE VIEW v_active_leads AS
SELECT 
    l.*,
    COUNT(DISTINCT c.id) as total_conversations,
    COUNT(DISTINCT a.id) as total_appointments,
    MAX(c.created_at) as last_message_at,
    MAX(a.appointment_date) as next_appointment_date
FROM leads l
LEFT JOIN conversations c ON l.id = c.lead_id
LEFT JOIN appointments a ON l.id = a.lead_id AND a.status IN ('scheduled', 'confirmed') AND a.is_active = true
WHERE l.is_active = true
GROUP BY l.id;

-- Upcoming appointments
CREATE OR REPLACE VIEW v_upcoming_appointments AS
SELECT 
    a.*,
    l.full_name as lead_name,
    l.phone as lead_phone,
    l.email as lead_email,
    l.status as lead_status
FROM appointments a
JOIN leads l ON a.lead_id = l.id
WHERE a.appointment_date > CURRENT_TIMESTAMP
    AND a.status IN ('scheduled', 'confirmed')
    AND a.is_active = true
ORDER BY a.appointment_date ASC;

-- Leads requiring follow-up
CREATE OR REPLACE VIEW v_leads_needing_followup AS
SELECT 
    l.*,
    EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - l.last_contact_date))/3600 as hours_since_contact,
    COUNT(c.id) as message_count
FROM leads l
LEFT JOIN conversations c ON l.id = c.lead_id
WHERE l.is_active = true
    AND l.status NOT IN ('completed', 'not_interested', 'invalid')
    AND (
        -- No contact in 24 hours and status is new/contacted
        (l.last_contact_date IS NULL OR l.last_contact_date < CURRENT_TIMESTAMP - INTERVAL '24 hours')
        AND l.status IN ('new', 'contacted')
        OR
        -- No contact in 48 hours and status is interested
        (l.last_contact_date < CURRENT_TIMESTAMP - INTERVAL '48 hours' AND l.status = 'interested')
        OR
        -- Has specific follow-up date that has passed
        (l.next_follow_up_date IS NOT NULL AND l.next_follow_up_date <= CURRENT_TIMESTAMP)
    )
GROUP BY l.id
ORDER BY l.lead_score DESC, l.last_contact_date ASC NULLS FIRST;

-- =====================================================
-- UTILITY FUNCTIONS
-- =====================================================

-- Function to calculate conversion rate
CREATE OR REPLACE FUNCTION get_conversion_rate(
    start_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP - INTERVAL '30 days',
    end_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)
RETURNS TABLE (
    total_leads BIGINT,
    leads_with_appointments BIGINT,
    conversion_rate NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        COUNT(*)::BIGINT as total_leads,
        COUNT(CASE WHEN has_appointment THEN 1 END)::BIGINT as leads_with_appointments,
        ROUND(
            COUNT(CASE WHEN has_appointment THEN 1 END)::NUMERIC / 
            NULLIF(COUNT(*)::NUMERIC, 0) * 100, 
            2
        ) as conversion_rate
    FROM leads
    WHERE created_at BETWEEN start_date AND end_date
        AND is_active = true;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- SAMPLE DATA (Optional - for testing)
-- =====================================================

-- Uncomment to insert sample data
/*
INSERT INTO leads (full_name, phone, email, source, interested_service, status, lead_score)
VALUES 
    ('Ahmet Yılmaz', '+905551234567', 'ahmet@example.com', 'facebook_ads', 'Digital Marketing', 'new', 75),
    ('Ayşe Demir', '+905557654321', 'ayse@example.com', 'google_ads', 'Web Development', 'contacted', 85),
    ('Mehmet Kaya', '+905559876543', 'mehmet@example.com', 'website', 'SEO Services', 'interested', 90);
*/

-- =====================================================
-- GRANTS (Optional - adjust based on your setup)
-- =====================================================

-- Grant permissions to n8n user (create this user if needed)
-- CREATE USER n8n_user WITH PASSWORD 'secure_password';
-- GRANT CONNECT ON DATABASE lead_management TO n8n_user;
-- GRANT USAGE ON SCHEMA public TO n8n_user;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO n8n_user;
-- GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO n8n_user;

-- =====================================================
-- END OF SCHEMA
-- =====================================================

-- Verify installation
SELECT 'Database schema created successfully!' as status;
SELECT 'Tables created: ' || COUNT(*) as tables_count FROM information_schema.tables WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

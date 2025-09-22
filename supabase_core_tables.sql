-- Core Tables for SafeTravel Tourist Safety System
-- Copy and paste these into Supabase SQL Editor

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- Users table (extends Supabase auth.users)
CREATE TABLE public.users (
    id UUID REFERENCES auth.users(id) PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    phone TEXT,
    date_of_birth DATE,
    nationality TEXT,
    emergency_contact TEXT,
    emergency_phone TEXT,
    health_conditions TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tourist profiles table
CREATE TABLE public.tourist_profiles (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    experience_level TEXT CHECK (experience_level IN ('beginner', 'intermediate', 'expert')),
    preferred_language TEXT DEFAULT 'en',
    travel_style TEXT CHECK (travel_style IN ('solo', 'group', 'family', 'business')),
    safety_preferences JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Locations table
CREATE TABLE public.locations (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    country TEXT DEFAULT 'India',
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    location_type TEXT CHECK (location_type IN ('monument', 'hotel', 'restaurant', 'transport', 'hospital', 'police', 'tourist_spot')),
    safety_score INTEGER CHECK (safety_score >= 1 AND safety_score <= 10),
    description TEXT,
    amenities JSONB DEFAULT '[]',
    opening_hours JSONB DEFAULT '{}',
    entry_fee DECIMAL(10, 2),
    capacity INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Trips table
CREATE TABLE public.trips (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status TEXT CHECK (status IN ('planned', 'active', 'completed', 'cancelled')) DEFAULT 'planned',
    budget DECIMAL(10, 2),
    currency TEXT DEFAULT 'INR',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Trip locations (many-to-many relationship)
CREATE TABLE public.trip_locations (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    trip_id UUID REFERENCES public.trips(id) ON DELETE CASCADE,
    location_id UUID REFERENCES public.locations(id) ON DELETE CASCADE,
    visit_date DATE,
    visit_time TIME,
    duration_hours DECIMAL(4, 2),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Safety incidents table
CREATE TABLE public.safety_incidents (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    location_id UUID REFERENCES public.locations(id),
    incident_type TEXT CHECK (incident_type IN ('theft', 'harassment', 'accident', 'medical', 'lost', 'scam', 'other')),
    severity TEXT CHECK (severity IN ('low', 'medium', 'high', 'critical')) DEFAULT 'medium',
    description TEXT NOT NULL,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    reported_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    resolved_at TIMESTAMP WITH TIME ZONE,
    status TEXT CHECK (status IN ('reported', 'investigating', 'resolved', 'closed')) DEFAULT 'reported',
    police_report_number TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Emergency contacts table
CREATE TABLE public.emergency_contacts (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    location_id UUID REFERENCES public.locations(id) ON DELETE CASCADE,
    contact_type TEXT CHECK (contact_type IN ('police', 'hospital', 'fire', 'tourist_helpline', 'embassy')),
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    address TEXT,
    available_24_7 BOOLEAN DEFAULT false,
    languages TEXT[] DEFAULT '{"en"}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Safety alerts table
CREATE TABLE public.safety_alerts (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    location_id UUID REFERENCES public.locations(id) ON DELETE CASCADE,
    alert_type TEXT CHECK (alert_type IN ('weather', 'crime', 'traffic', 'health', 'political', 'natural_disaster')),
    severity TEXT CHECK (severity IN ('low', 'medium', 'high', 'critical')) DEFAULT 'medium',
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    effective_from TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    effective_until TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT true,
    created_by UUID REFERENCES public.users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tourist check-ins table (for real-time tracking)
CREATE TABLE public.tourist_checkins (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    location_id UUID REFERENCES public.locations(id) ON DELETE CASCADE,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    checkin_time TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    checkout_time TIMESTAMP WITH TIME ZONE,
    safety_status TEXT CHECK (safety_status IN ('safe', 'caution', 'unsafe')) DEFAULT 'safe',
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Chat messages table (for chatbot)
CREATE TABLE public.chat_messages (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    session_id TEXT NOT NULL,
    message_type TEXT CHECK (message_type IN ('user', 'bot', 'system')) DEFAULT 'user',
    content TEXT NOT NULL,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Weather data table
CREATE TABLE public.weather_data (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    location_id UUID REFERENCES public.locations(id) ON DELETE CASCADE,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    temperature DECIMAL(5, 2),
    humidity INTEGER,
    wind_speed DECIMAL(5, 2),
    visibility DECIMAL(5, 2),
    uv_index INTEGER,
    conditions TEXT,
    weather_risk_score INTEGER CHECK (weather_risk_score >= 1 AND weather_risk_score <= 10),
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crime data table (NCRB integration)
CREATE TABLE public.crime_data (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    location_id UUID REFERENCES public.locations(id) ON DELETE CASCADE,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    crime_type TEXT CHECK (crime_type IN ('theft', 'assault', 'robbery', 'fraud', 'sexual_crime', 'cyber_crime', 'other')),
    incident_count INTEGER DEFAULT 0,
    risk_score INTEGER CHECK (risk_score >= 1 AND risk_score <= 10),
    data_source TEXT DEFAULT 'NCRB',
    period_start DATE,
    period_end DATE,
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX idx_locations_coordinates ON public.locations USING GIST (ST_Point(longitude, latitude));
CREATE INDEX idx_tourist_checkins_coordinates ON public.tourist_checkins USING GIST (ST_Point(longitude, latitude));
CREATE INDEX idx_safety_incidents_coordinates ON public.safety_incidents USING GIST (ST_Point(longitude, latitude));
CREATE INDEX idx_weather_data_coordinates ON public.weather_data USING GIST (ST_Point(longitude, latitude));
CREATE INDEX idx_crime_data_coordinates ON public.crime_data USING GIST (ST_Point(longitude, latitude));

CREATE INDEX idx_trips_user_id ON public.trips(user_id);
CREATE INDEX idx_trip_locations_trip_id ON public.trip_locations(trip_id);
CREATE INDEX idx_safety_incidents_user_id ON public.safety_incidents(user_id);
CREATE INDEX idx_tourist_checkins_user_id ON public.tourist_checkins(user_id);
CREATE INDEX idx_chat_messages_user_id ON public.chat_messages(user_id);
CREATE INDEX idx_chat_messages_session_id ON public.chat_messages(session_id);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply updated_at triggers
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_tourist_profiles_updated_at BEFORE UPDATE ON public.tourist_profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_locations_updated_at BEFORE UPDATE ON public.locations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_trips_updated_at BEFORE UPDATE ON public.trips FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_safety_incidents_updated_at BEFORE UPDATE ON public.safety_incidents FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_emergency_contacts_updated_at BEFORE UPDATE ON public.emergency_contacts FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_safety_alerts_updated_at BEFORE UPDATE ON public.safety_alerts FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Row Level Security (RLS) policies
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tourist_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trips ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trip_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.safety_incidents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tourist_checkins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_messages ENABLE ROW LEVEL SECURITY;

-- Users can only see and modify their own data
CREATE POLICY "Users can view own profile" ON public.users FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON public.users FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can view own tourist profile" ON public.tourist_profiles FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update own tourist profile" ON public.tourist_profiles FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own tourist profile" ON public.tourist_profiles FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own trips" ON public.trips FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update own trips" ON public.trips FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own trips" ON public.trips FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own trip locations" ON public.trip_locations FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.trips WHERE id = trip_id AND user_id = auth.uid())
);

CREATE POLICY "Users can view own safety incidents" ON public.safety_incidents FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own safety incidents" ON public.safety_incidents FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own checkins" ON public.tourist_checkins FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own checkins" ON public.tourist_checkins FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own chat messages" ON public.chat_messages FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own chat messages" ON public.chat_messages FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Public read access for locations, emergency contacts, safety alerts, weather, and crime data
CREATE POLICY "Anyone can view locations" ON public.locations FOR SELECT USING (true);
CREATE POLICY "Anyone can view emergency contacts" ON public.emergency_contacts FOR SELECT USING (true);
CREATE POLICY "Anyone can view safety alerts" ON public.safety_alerts FOR SELECT USING (true);
CREATE POLICY "Anyone can view weather data" ON public.weather_data FOR SELECT USING (true);
CREATE POLICY "Anyone can view crime data" ON public.crime_data FOR SELECT USING (true);

-- Insert sample data
INSERT INTO public.locations (name, city, state, latitude, longitude, location_type, safety_score, description) VALUES
('Red Fort', 'Delhi', 'Delhi', 28.6562, 77.2410, 'monument', 7, 'Historic fort and UNESCO World Heritage Site'),
('Taj Mahal', 'Agra', 'Uttar Pradesh', 27.1751, 78.0421, 'monument', 8, 'Iconic white marble mausoleum'),
('Qutub Minar', 'Delhi', 'Delhi', 28.5245, 77.1855, 'monument', 6, 'Tallest brick minaret in the world'),
('Hawa Mahal', 'Jaipur', 'Rajasthan', 26.9239, 75.8267, 'monument', 7, 'Palace of Winds with intricate facade'),
('India Gate', 'Delhi', 'Delhi', 28.6129, 77.2295, 'monument', 8, 'War memorial arch'),
('Connaught Place', 'Delhi', 'Delhi', 28.6304, 77.2177, 'tourist_spot', 6, 'Commercial and business center'),
('Karol Bagh', 'Delhi', 'Delhi', 28.6517, 77.1909, 'tourist_spot', 4, 'Shopping and residential area'),
('Gateway of India', 'Mumbai', 'Maharashtra', 18.9220, 72.8347, 'monument', 7, 'Historic arch monument'),
('Marine Drive', 'Mumbai', 'Maharashtra', 18.9441, 72.8239, 'tourist_spot', 8, 'Scenic coastal road'),
('Cubbon Park', 'Bangalore', 'Karnataka', 12.9716, 77.5946, 'tourist_spot', 9, 'Urban park and green space'),
('City Palace', 'Jaipur', 'Rajasthan', 26.9258, 75.8239, 'monument', 8, 'Royal palace complex'),
('Amber Fort', 'Jaipur', 'Rajasthan', 26.9855, 75.8513, 'monument', 7, 'Historic hilltop fort');

INSERT INTO public.emergency_contacts (location_id, contact_type, name, phone, available_24_7) VALUES
((SELECT id FROM public.locations WHERE name = 'Red Fort'), 'police', 'Delhi Police Control Room', '100', true),
((SELECT id FROM public.locations WHERE name = 'Taj Mahal'), 'police', 'Agra Police Control Room', '100', true),
((SELECT id FROM public.locations WHERE name = 'Qutub Minar'), 'police', 'Delhi Police Control Room', '100', true),
((SELECT id FROM public.locations WHERE name = 'Hawa Mahal'), 'police', 'Jaipur Police Control Room', '100', true),
((SELECT id FROM public.locations WHERE name = 'India Gate'), 'police', 'Delhi Police Control Room', '100', true),
((SELECT id FROM public.locations WHERE name = 'Gateway of India'), 'police', 'Mumbai Police Control Room', '100', true),
((SELECT id FROM public.locations WHERE name = 'Cubbon Park'), 'police', 'Bangalore Police Control Room', '100', true);

-- Create a function to get nearby locations
CREATE OR REPLACE FUNCTION get_nearby_locations(
    user_lat DECIMAL(10, 8),
    user_lng DECIMAL(11, 8),
    radius_km INTEGER DEFAULT 10
)
RETURNS TABLE (
    id UUID,
    name TEXT,
    city TEXT,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    location_type TEXT,
    safety_score INTEGER,
    distance_km DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        l.id,
        l.name,
        l.city,
        l.latitude,
        l.longitude,
        l.location_type,
        l.safety_score,
        ST_Distance(
            ST_Point(user_lng, user_lat)::geography,
            ST_Point(l.longitude, l.latitude)::geography
        ) / 1000 as distance_km
    FROM public.locations l
    WHERE ST_DWithin(
        ST_Point(user_lng, user_lat)::geography,
        ST_Point(l.longitude, l.latitude)::geography,
        radius_km * 1000
    )
    ORDER BY distance_km;
END;
$$ LANGUAGE plpgsql;

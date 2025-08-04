-- Sample data for testing the app
-- Run this in your Supabase SQL Editor to add test data

-- Insert sample compound
INSERT INTO compounds (owner_id, name, description, street, area, city, province, amenities, tags, status) VALUES
(
  '00000000-0000-0000-0000-000000000000', -- You'll need to replace this with a real user ID
  'Green Valley Residences',
  'Modern compound with all amenities in the heart of Sandton',
  '123 Rivonia Road',
  'Sandton',
  'Johannesburg',
  'Gauteng',
  '{"wifi", "parking", "security", "pool", "gym"}',
  '{"business_district", "transport_nearby", "student_friendly"}',
  'active'
);

-- Insert sample compound 2
INSERT INTO compounds (owner_id, name, description, street, area, city, province, amenities, tags, status) VALUES
(
  '00000000-0000-0000-0000-000000000000', -- You'll need to replace this with a real user ID
  'City View Apartments',
  'Affordable accommodation near university',
  '45 Jan Smuts Avenue',
  'Braamfontein',
  'Johannesburg',
  'Gauteng',
  '{"wifi", "security", "laundry"}',
  '{"student_friendly", "university_nearby", "affordable"}',
  'active'
);

-- Insert sample properties (you'll need to replace compound_id with actual IDs from compounds table)
INSERT INTO properties (compound_id, owner_id, business_type, property_type, property_name, status) VALUES
(
  (SELECT id FROM compounds WHERE name = 'Green Valley Residences' LIMIT 1),
  '00000000-0000-0000-0000-000000000000',
  'long_stay',
  'Bachelor',
  'Executive Bachelor Suites',
  'active'
);

INSERT INTO properties (compound_id, owner_id, business_type, property_type, property_name, status) VALUES
(
  (SELECT id FROM compounds WHERE name = 'City View Apartments' LIMIT 1),
  '00000000-0000-0000-0000-000000000000',
  'long_stay',
  'Sharing',
  'Student Shared Rooms',
  'active'
);

-- Insert sample rooms (you'll need to replace property_id and compound_id with actual IDs)
INSERT INTO rooms (
  property_id, 
  compound_id, 
  owner_id, 
  room_name, 
  business_type, 
  monthly_price, 
  total_quantity, 
  available_quantity, 
  status
) VALUES
(
  (SELECT id FROM properties WHERE property_name = 'Executive Bachelor Suites' LIMIT 1),
  (SELECT id FROM compounds WHERE name = 'Green Valley Residences' LIMIT 1),
  '00000000-0000-0000-0000-000000000000',
  'Executive Bachelor Room',
  'long_stay',
  1800.00,
  5,
  3,
  'active'
);

INSERT INTO rooms (
  property_id, 
  compound_id, 
  owner_id, 
  room_name, 
  business_type, 
  monthly_price, 
  total_quantity, 
  available_quantity, 
  status
) VALUES
(
  (SELECT id FROM properties WHERE property_name = 'Student Shared Rooms' LIMIT 1),
  (SELECT id FROM compounds WHERE name = 'City View Apartments' LIMIT 1),
  '00000000-0000-0000-0000-000000000000',
  'Shared Student Room',
  'long_stay',
  950.00,
  10,
  7,
  'active'
);
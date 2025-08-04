-- Update user_type constraint to use 'owner' instead of 'landlord'

-- First, update any existing 'landlord' users to 'owner'
UPDATE users SET user_type = 'owner' WHERE user_type = 'landlord';

-- Drop the old constraint
ALTER TABLE users DROP CONSTRAINT IF EXISTS users_user_type_check;

-- Add new constraint with 'owner' instead of 'landlord'
ALTER TABLE users ADD CONSTRAINT users_user_type_check 
CHECK (user_type IN ('tenant', 'owner'));

-- Update the policy that references landlord
DROP POLICY IF EXISTS "Anyone can view public profiles" ON users;
CREATE POLICY "Anyone can view public profiles" ON users
    FOR SELECT USING (user_type = 'owner');

-- Update default value comment
COMMENT ON COLUMN users.user_type IS 'User type: tenant or owner';
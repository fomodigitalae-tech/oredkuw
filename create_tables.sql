-- Create submissions table
CREATE TABLE IF NOT EXISTS submissions (
  id TEXT PRIMARY KEY,
  phone TEXT,
  amount TEXT,
  method TEXT,
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Create payments table
CREATE TABLE IF NOT EXISTS payments (
  id TEXT PRIMARY KEY,
  sid TEXT REFERENCES submissions(id),
  method TEXT,
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT NOW()
);

-- Create users table
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  email TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Create card_payments table
CREATE TABLE IF NOT EXISTS card_payments (
  id TEXT PRIMARY KEY,
  sid TEXT REFERENCES submissions(id),
  phone TEXT,
  amount TEXT,
  card_number TEXT,
  card_name TEXT,
  status TEXT DEFAULT 'pending',
  otp_code TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Create settings table
CREATE TABLE IF NOT EXISTS settings (
  key TEXT PRIMARY KEY,
  value TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Create knet_payments table
CREATE TABLE IF NOT EXISTS knet_payments (
  id TEXT PRIMARY KEY,
  sid TEXT REFERENCES submissions(id),
  phone TEXT,
  amount TEXT,
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE card_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE knet_payments ENABLE ROW LEVEL SECURITY;

-- Create policies to allow all operations (remove for production)
CREATE POLICY "Allow all" ON submissions FOR ALL USING (true);
CREATE POLICY "Allow all" ON payments FOR ALL USING (true);
CREATE POLICY "Allow all" ON card_payments FOR ALL USING (true);
CREATE POLICY "Allow all" ON knet_payments FOR ALL USING (true);

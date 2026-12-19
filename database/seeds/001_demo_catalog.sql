-- Local/demo catalogue only. Apply after migrations 001-004.
-- All records below are clearly marked as demo data; never use as real merchants.
INSERT INTO accounts (id, role, status, full_name, email, preferred_language)
VALUES ('10000000-0000-4000-8000-000000000001', 'merchant', 'active',
        'MealGo Demo Merchant', 'demo-merchant@mealgo.local', 'sw')
ON CONFLICT (id) DO NOTHING;

INSERT INTO merchants (id, owner_account_id, display_name, description, verification_status)
VALUES ('20000000-0000-4000-8000-000000000001',
        '10000000-0000-4000-8000-000000000001',
        'MealGo Demo Kitchen', 'Sample menu for local development only', 'approved')
ON CONFLICT (id) DO NOTHING;

INSERT INTO merchant_branches (id, merchant_id, name, address_text, phone, is_open)
VALUES ('30000000-0000-4000-8000-000000000001',
        '20000000-0000-4000-8000-000000000001',
        'Demo Kitchen - Morogoro', 'Demo address, Morogoro, Tanzania',
        '+255700000000', true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO categories (id, name, sort_order, is_active) VALUES
('40000000-0000-4000-8000-000000000001', 'Meals', 1, true),
('40000000-0000-4000-8000-000000000002', 'Pizza', 2, true),
('40000000-0000-4000-8000-000000000003', 'Drinks', 3, true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO meals (id, branch_id, category_id, name, description, price_tzs, is_available)
VALUES
('50000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '40000000-0000-4000-8000-000000000001', 'Chicken and Chips', 'Demo menu item; confirm actual merchant pricing before use.', 12000, true),
('50000000-0000-4000-8000-000000000002', '30000000-0000-4000-8000-000000000001', '40000000-0000-4000-8000-000000000002', 'Classic Pizza', 'Demo menu item; confirm actual merchant pricing before use.', 18000, true),
('50000000-0000-4000-8000-000000000003', '30000000-0000-4000-8000-000000000001', '40000000-0000-4000-8000-000000000003', 'Fresh Juice', 'Demo menu item; confirm actual merchant pricing before use.', 4000, true)
ON CONFLICT (id) DO NOTHING;

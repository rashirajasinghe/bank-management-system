\connect bank_db bank_owner
insert into branch(code, name, address) values
('NY01','New York Main','123 Broadway, NY'),
('SF01','San Francisco','1 Market St, CA');
insert into customer(external_id, full_name, email, phone) values
('CUST-001','Alice Johnson','alice@example.com','+1-111-111-1111'),
('CUST-002','Bob Smith','bob@example.com','+1-222-222-2222');
insert into account(customer_id, branch_id, account_number, account_type, currency, balance) values
(1,1,'10000001','checking','USD',1000.00),
(2,2,'20000001','savings','USD',500.00);
insert into user_login(username, password_hash, role_name, customer_id) values
('alice','hash1','customer',1),
('bob','hash2','customer',2);
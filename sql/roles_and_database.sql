create role bank_owner login password 'change_me_owner';
create role bank_app login password 'change_me_app';
create role bank_read login password 'change_me_read';
create database bank_db owner bank_owner;
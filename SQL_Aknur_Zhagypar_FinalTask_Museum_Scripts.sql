SELECT 'CREATE DATABASE museum_db'
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'museum_db')\gexec
\connect museum_db

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'museum_manager') THEN
        CREATE ROLE museum_manager LOGIN;
    END IF;
END $$;
ALTER ROLE museum_manager NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;

CREATE SCHEMA IF NOT EXISTS museum;
REVOKE ALL ON SCHEMA museum FROM PUBLIC;
GRANT CONNECT ON DATABASE museum_db TO museum_manager;
GRANT USAGE ON SCHEMA museum TO museum_manager;

CREATE TABLE IF NOT EXISTS museum.departments (
    department_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    department_code VARCHAR(12) NOT NULL UNIQUE,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS museum.employees (
    employee_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    department_id BIGINT NOT NULL REFERENCES museum.departments(department_id),
    email VARCHAR(254) NOT NULL UNIQUE,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    job_title VARCHAR(80) NOT NULL,
    hire_date DATE NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS museum.visitors (
    visitor_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email VARCHAR(254) NOT NULL UNIQUE,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    phone VARCHAR(30),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS museum.storage_locations (
    storage_location_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    location_code VARCHAR(20) NOT NULL UNIQUE,
    building VARCHAR(80) NOT NULL,
    room VARCHAR(40) NOT NULL,
    climate_controlled BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO museum.departments (department_code, department_name, description, created_at) VALUES
('COLL','Collections','Collection research and care', CURRENT_TIMESTAMP - INTERVAL '80 days'),
('EXHB','Exhibitions','Exhibition planning', CURRENT_TIMESTAMP - INTERVAL '75 days'),
('EDUC','Education','Learning programmes', CURRENT_TIMESTAMP - INTERVAL '70 days'),
('VISR','Visitor Services','Visitor support and ticketing', CURRENT_TIMESTAMP - INTERVAL '65 days'),
('CONS','Conservation','Preservation and restoration', CURRENT_TIMESTAMP - INTERVAL '60 days'),
('ARCH','Archives','Museum records and archives', CURRENT_TIMESTAMP - INTERVAL '55 days')
ON CONFLICT DO NOTHING;

INSERT INTO museum.employees (department_id,email,first_name,last_name,job_title,hire_date,created_at)
SELECT d.department_id, v.email, v.first_name, v.last_name, v.job_title, v.hire_date, v.created_at
FROM (VALUES
 ('COLL','amina.sadykova@museum.example','Amina','Sadykova','Curator',DATE '2024-03-12',CURRENT_TIMESTAMP-INTERVAL '75 days'),
 ('EXHB','timur.askarov@museum.example','Timur','Askarov','Exhibition Manager',DATE '2023-08-01',date_trunc('day', CURRENT_TIMESTAMP)-INTERVAL '70 days'),
 ('EDUC','dana.kim@museum.example','Dana','Kim','Education Officer',DATE '2024-01-20',CURRENT_TIMESTAMP-INTERVAL '65 days'),
 ('VISR','arman.lee@museum.example','Arman','Lee','Visitor Services Officer',DATE '2022-11-05',date_trunc('day', CURRENT_TIMESTAMP)-INTERVAL '60 days'),
 ('CONS','aliya.park@museum.example','Aliya','Park','Conservator',DATE '2021-06-14',CURRENT_TIMESTAMP-INTERVAL '58 days'),
 ('ARCH','nurlan.cho@museum.example','Nurlan','Cho','Archivist',DATE '2020-09-09',CURRENT_TIMESTAMP-INTERVAL '52 days')
) AS v(dept_code,email,first_name,last_name,job_title,hire_date,created_at)
JOIN museum.departments d ON d.department_code=v.dept_code
ON CONFLICT (email) DO NOTHING;

INSERT INTO museum.visitors (email,first_name,last_name,phone,created_at) VALUES
('visitor01@example.com','Mira','Omarova','+77010000001',CURRENT_TIMESTAMP-INTERVAL '72 days'),
('visitor02@example.com','Alex','Brown','+77010000002',CURRENT_TIMESTAMP-INTERVAL '68 days'),
('visitor03@example.com','Sara','Kim','+77010000003',CURRENT_TIMESTAMP-INTERVAL '64 days'),
('visitor04@example.com','Daniyar','Aliyev','+77010000004',CURRENT_TIMESTAMP-INTERVAL '59 days'),
('visitor05@example.com','Lina','Chen','+77010000005',CURRENT_TIMESTAMP-INTERVAL '54 days'),
('visitor06@example.com','Noah','Smith','+77010000006',CURRENT_TIMESTAMP-INTERVAL '49 days')
ON CONFLICT (email) DO NOTHING;

INSERT INTO museum.storage_locations (location_code,building,room,climate_controlled,created_at) VALUES
('ST-A01','Main Building','A01',TRUE,CURRENT_TIMESTAMP-INTERVAL '78 days'),
('ST-A02','Main Building','A02',TRUE,CURRENT_TIMESTAMP-INTERVAL '73 days'),
('ST-B01','Archive Wing','B01',TRUE,CURRENT_TIMESTAMP-INTERVAL '67 days'),
('ST-B02','Archive Wing','B02',FALSE,CURRENT_TIMESTAMP-INTERVAL '62 days'),
('ST-C01','Conservation Wing','C01',TRUE,CURRENT_TIMESTAMP-INTERVAL '57 days'),
('ST-C02','Conservation Wing','C02',FALSE,CURRENT_TIMESTAMP-INTERVAL '50 days')
ON CONFLICT (location_code) DO NOTHING;

INSERT INTO museum.collection_items
(storage_location_id,acquired_by_employee_id,accession_no,item_name,item_type,condition_status,acquisition_date,estimated_value,created_at)

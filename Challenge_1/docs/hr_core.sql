--
-- PostgreSQL database dump
--

\restrict rilg19hP4Dxps1f4nSOd9LioRvq6b4cTEozefBUiVpHja10OF0aYKghr9oMTNlx

-- Dumped from database version 19.0 (Debian 19.0-2.pgdg13+1)
-- Dumped by pg_dump version 19.0 (Debian 19.0-2.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: departments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.departments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    enterprise_id uuid NOT NULL,
    department_name character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: employees; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employees (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    enterprise_id uuid NOT NULL,
    user_id uuid,
    department_id uuid NOT NULL,
    manager_id uuid,
    employee_name character varying(150) NOT NULL,
    email character varying(150),
    phone character varying(30),
    job_role character varying(100),
    hire_date date,
    salary numeric(15,2),
    status character varying(30) DEFAULT 'ACTIVE'::character varying NOT NULL,
    CONSTRAINT employees_check CHECK (((manager_id IS NULL) OR (manager_id <> id))),
    CONSTRAINT employees_salary_check CHECK (((salary IS NULL) OR (salary >= (0)::numeric))),
    CONSTRAINT employees_status_check CHECK (((status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'INACTIVE'::character varying, 'ON_LEAVE'::character varying, 'TERMINATED'::character varying])::text[])))
);


--
-- Name: enterprises; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.enterprises (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    company_name character varying(150) NOT NULL,
    email character varying(150) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: payroll_milestones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payroll_milestones (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    payroll_period_id uuid NOT NULL,
    task_name character varying(150) NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying NOT NULL,
    progress numeric(5,2) DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT payroll_milestones_progress_check CHECK (((progress >= (0)::numeric) AND (progress <= (100)::numeric))),
    CONSTRAINT payroll_milestones_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'IN_PROGRESS'::character varying, 'COMPLETED'::character varying, 'FAILED'::character varying])::text[])))
);


--
-- Name: payroll_periods; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payroll_periods (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    enterprise_id uuid NOT NULL,
    period_code character varying(50) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    payment_date date,
    total_employees integer DEFAULT 0 NOT NULL,
    total_amount numeric(15,2) DEFAULT 0 NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying NOT NULL,
    CONSTRAINT payroll_periods_check CHECK ((start_date <= end_date)),
    CONSTRAINT payroll_periods_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'IN_PROGRESS'::character varying, 'COMPLETED'::character varying, 'CANCELLED'::character varying])::text[]))),
    CONSTRAINT payroll_periods_total_amount_check CHECK ((total_amount >= (0)::numeric)),
    CONSTRAINT payroll_periods_total_employees_check CHECK ((total_employees >= 0))
);


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permissions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    permission_name character varying(150) NOT NULL,
    permission_code character varying(150) NOT NULL,
    module_name character varying(100) NOT NULL,
    description text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_permissions (
    role_id uuid NOT NULL,
    permission_id uuid NOT NULL,
    granted_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    enterprise_id uuid NOT NULL,
    role_name character varying(100) NOT NULL,
    role_code character varying(100) NOT NULL,
    description text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_roles (
    user_id uuid NOT NULL,
    role_id uuid NOT NULL,
    assigned_at timestamp with time zone DEFAULT now() NOT NULL,
    assigned_by uuid
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    enterprise_id uuid NOT NULL,
    full_name character varying(200) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash text NOT NULL,
    phone_number character varying(30),
    avatar_url text,
    account_status character varying(30) DEFAULT 'PENDING'::character varying NOT NULL,
    email_verified_at timestamp with time zone,
    last_login_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT users_account_status_check CHECK (((account_status)::text = ANY ((ARRAY['PENDING'::character varying, 'ACTIVE'::character varying, 'SUSPENDED'::character varying, 'DEACTIVATED'::character varying])::text[])))
);


--
-- Data for Name: departments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.departments (id, enterprise_id, department_name, created_at) FROM stdin;
55555555-5555-5555-5555-555555555551	11111111-1111-1111-1111-111111111111	Engineering	2026-11-26 15:24:30.312197+00
55555555-5555-5555-5555-555555555552	11111111-1111-1111-1111-111111111111	Sales	2026-11-26 15:24:30.312197+00
55555555-5555-5555-5555-555555555553	11111111-1111-1111-1111-111111111111	Marketing	2026-11-26 15:24:30.312197+00
55555555-5555-5555-5555-555555555554	11111111-1111-1111-1111-111111111111	Operations	2026-11-26 15:24:30.312197+00
55555555-5555-5555-5555-555555555555	11111111-1111-1111-1111-111111111111	Human Resources	2026-11-26 15:24:30.312197+00
\.


--
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.employees (id, enterprise_id, user_id, department_id, manager_id, employee_name, email, phone, job_role, hire_date, salary, status) FROM stdin;
76e09be2-0a3c-45a6-9db2-6b1a7314d162	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555551	\N	Benjamin Thorne	benjamin.thorne@hrcore.com	+1555010001	Lead UX Designer	2021-02-13	68500.00	ACTIVE
68e34017-0178-4518-988d-b82026dd8a1a	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555552	\N	Elena Rodriguez	elena.rodriguez@hrcore.com	+1555010002	Senior Developer	2021-03-28	72000.00	ACTIVE
d3f48477-85fb-4ada-ad90-02868f80ce0e	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555553	\N	Marcus Sterling	marcus.sterling@hrcore.com	+1555010003	VP of Sales	2021-05-10	75500.00	ACTIVE
94946f8f-11d5-4927-91db-eadb32d97ff5	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555554	d3f48477-85fb-4ada-ad90-02868f80ce0e	Sophia Lim	sophia.lim@hrcore.com	+1555010004	Content Strategist	2021-06-22	79000.00	ACTIVE
977b59ec-5bcd-4560-bdd3-48218fc22309	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555555	d3f48477-85fb-4ada-ad90-02868f80ce0e	David Chen	david.chen@hrcore.com	+1555010005	Operations Manager	2021-08-04	82500.00	ACTIVE
55842ed6-badf-4029-a5dc-729d535d098b	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555551	d3f48477-85fb-4ada-ad90-02868f80ce0e	Olivia Bennett	olivia.bennett@hrcore.com	+1555010006	Frontend Developer	2021-09-16	86000.00	ACTIVE
2968ad77-54e7-4b20-8f1a-d02df1552428	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555552	d3f48477-85fb-4ada-ad90-02868f80ce0e	James Anderson	james.anderson@hrcore.com	+1555010007	Backend Developer	2021-10-29	89500.00	ACTIVE
11e03135-339e-4c76-a3d6-2c37028783d7	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555553	68e34017-0178-4518-988d-b82026dd8a1a	Isabella Martinez	isabella.martinez@hrcore.com	+1555010008	Sales Executive	2021-12-11	93000.00	ACTIVE
01500948-8560-40c8-91f1-ce667f18c41f	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555554	68e34017-0178-4518-988d-b82026dd8a1a	William Carter	william.carter@hrcore.com	+1555010009	Marketing Specialist	2022-01-23	96500.00	ACTIVE
f9eb066b-e384-45a6-a298-ee08105be8ad	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555555	68e34017-0178-4518-988d-b82026dd8a1a	Charlotte Wilson	charlotte.wilson@hrcore.com	+1555010010	HR Specialist	2022-03-07	100000.00	ACTIVE
89850eb2-29d6-482d-ad7f-f617c7be267b	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555551	68e34017-0178-4518-988d-b82026dd8a1a	Henry Thomas	henry.thomas@hrcore.com	+1555010011	Project Manager	2022-04-19	103500.00	ACTIVE
01d73b91-a9cf-4826-b56f-20b1a3ff0436	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555552	76e09be2-0a3c-45a6-9db2-6b1a7314d162	Amelia Garcia	amelia.garcia@hrcore.com	+1555010012	UI Designer	2022-06-01	107000.00	ACTIVE
d4a7e66a-7776-41c2-a217-401a988be5f1	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555553	76e09be2-0a3c-45a6-9db2-6b1a7314d162	Lucas Martin	lucas.martin@hrcore.com	+1555010013	Data Analyst	2022-07-14	110500.00	ACTIVE
2321f5a0-ac04-4ed6-b511-8b6db04662bc	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555554	76e09be2-0a3c-45a6-9db2-6b1a7314d162	Mia Thompson	mia.thompson@hrcore.com	+1555010014	Account Executive	2022-08-26	114000.00	ACTIVE
c63cc9e6-668b-4f33-a1cd-f9f8a88a6ed3	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555555	76e09be2-0a3c-45a6-9db2-6b1a7314d162	Alexander Lee	alexander.lee@hrcore.com	+1555010015	Software Engineer	2022-10-08	117500.00	ACTIVE
86696b98-7234-4377-bd43-e24f9327caea	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555551	977b59ec-5bcd-4560-bdd3-48218fc22309	Emma Walker	emma.walker@hrcore.com	+1555010016	Product Manager	2022-11-20	121000.00	ACTIVE
bca62f81-6433-4b9d-8c00-28321a870c7e	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555552	977b59ec-5bcd-4560-bdd3-48218fc22309	Daniel Hall	daniel.hall@hrcore.com	+1555010017	Business Analyst	2023-01-02	124500.00	ACTIVE
41f49c46-306a-463f-a3d7-e26e75a65e24	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555553	977b59ec-5bcd-4560-bdd3-48218fc22309	Ava Young	ava.young@hrcore.com	+1555010018	Digital Marketer	2023-02-14	128000.00	ACTIVE
f8d33a91-4809-46c5-8121-ef5a226f4c2a	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555554	977b59ec-5bcd-4560-bdd3-48218fc22309	Matthew King	matthew.king@hrcore.com	+1555010019	HR Manager	2023-03-29	131500.00	ACTIVE
5e5d6665-1dd4-492f-9c4e-1a4e8b704cbc	11111111-1111-1111-1111-111111111111	\N	55555555-5555-5555-5555-555555555555	977b59ec-5bcd-4560-bdd3-48218fc22309	Grace Scott	grace.scott@hrcore.com	+1555010020	Finance Analyst	2023-05-11	135000.00	ACTIVE
\.


--
-- Data for Name: enterprises; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.enterprises (id, company_name, email, created_at) FROM stdin;
11111111-1111-1111-1111-111111111111	HR-Core Enterprise	admin@hrcore.com	2026-11-26 15:24:30.312197+00
\.


--
-- Data for Name: payroll_milestones; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payroll_milestones (id, payroll_period_id, task_name, status, progress, created_at) FROM stdin;
88888888-8888-8888-8888-888888888881	77777777-7777-7777-7777-777777777771	Run Payroll	COMPLETED	100.00	2026-11-26 15:24:30.312197+00
88888888-8888-8888-8888-888888888882	77777777-7777-7777-7777-777777777771	Calculate Absensi	COMPLETED	100.00	2026-11-26 15:24:30.312197+00
88888888-8888-8888-8888-888888888883	77777777-7777-7777-7777-777777777771	Calculate Business Trip	COMPLETED	100.00	2026-11-26 15:24:30.312197+00
88888888-8888-8888-8888-888888888884	77777777-7777-7777-7777-777777777771	Calculate Overtime	IN_PROGRESS	80.00	2026-11-26 15:24:30.312197+00
88888888-8888-8888-8888-888888888885	77777777-7777-7777-7777-777777777771	Calculate Health Insurance	PENDING	0.00	2026-11-26 15:24:30.312197+00
88888888-8888-8888-8888-888888888886	77777777-7777-7777-7777-777777777771	Generate Payroll Employee	PENDING	0.00	2026-11-26 15:24:30.312197+00
88888888-8888-8888-8888-888888888887	77777777-7777-7777-7777-777777777771	Wiring to Bank	PENDING	0.00	2026-11-26 15:24:30.312197+00
88888888-8888-8888-8888-888888888888	77777777-7777-7777-7777-777777777771	Send Notification to Employee	PENDING	0.00	2026-11-26 15:24:30.312197+00
\.


--
-- Data for Name: payroll_periods; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payroll_periods (id, enterprise_id, period_code, start_date, end_date, payment_date, total_employees, total_amount, status) FROM stdin;
77777777-7777-7777-7777-777777777771	11111111-1111-1111-1111-111111111111	PAY-2026-05	2026-05-01	2026-05-31	2026-05-28	20	2005000.00	IN_PROGRESS
77777777-7777-7777-7777-777777777772	11111111-1111-1111-1111-111111111111	PAY-2026-04	2026-04-01	2026-04-30	2026-04-28	20	2005000.00	COMPLETED
77777777-7777-7777-7777-777777777773	11111111-1111-1111-1111-111111111111	PAY-2026-03	2026-03-01	2026-03-31	2026-03-28	20	2005000.00	COMPLETED
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.permissions (id, permission_name, permission_code, module_name, description, created_at) FROM stdin;
44444444-4444-4444-4444-444444444441	View Employees	employee.view	Employee	View employee directory	2026-11-26 15:24:30.312197+00
44444444-4444-4444-4444-444444444442	Create Employee	employee.create	Employee	Create employee records	2026-11-26 15:24:30.312197+00
44444444-4444-4444-4444-444444444443	Update Employee	employee.update	Employee	Update employee records	2026-11-26 15:24:30.312197+00
44444444-4444-4444-4444-444444444444	View Payroll	payroll.view	Payroll	View payroll periods	2026-11-26 15:24:30.312197+00
44444444-4444-4444-4444-444444444445	Process Payroll	payroll.process	Payroll	Process payroll tasks	2026-11-26 15:24:30.312197+00
44444444-4444-4444-4444-444444444446	Update Milestone	milestone.update	Payroll	Update payroll milestone progress	2026-11-26 15:24:30.312197+00
\.


--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role_permissions (role_id, permission_id, granted_at) FROM stdin;
33333333-3333-3333-3333-333333333331	44444444-4444-4444-4444-444444444441	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333331	44444444-4444-4444-4444-444444444442	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333331	44444444-4444-4444-4444-444444444443	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333331	44444444-4444-4444-4444-444444444444	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333331	44444444-4444-4444-4444-444444444445	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333331	44444444-4444-4444-4444-444444444446	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333332	44444444-4444-4444-4444-444444444441	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333332	44444444-4444-4444-4444-444444444442	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333332	44444444-4444-4444-4444-444444444443	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333333	44444444-4444-4444-4444-444444444444	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333333	44444444-4444-4444-4444-444444444445	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333333	44444444-4444-4444-4444-444444444446	2026-11-26 15:24:30.312197+00
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (id, enterprise_id, role_name, role_code, description, created_at) FROM stdin;
33333333-3333-3333-3333-333333333331	11111111-1111-1111-1111-111111111111	Enterprise Admin	ENTERPRISE_ADMIN	Full enterprise administration	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333332	11111111-1111-1111-1111-111111111111	HR Admin	HR_ADMIN	Manage employee information	2026-11-26 15:24:30.312197+00
33333333-3333-3333-3333-333333333333	11111111-1111-1111-1111-111111111111	Payroll Admin	PAYROLL_ADMIN	Manage payroll processes	2026-11-26 15:24:30.312197+00
\.


--
-- Data for Name: user_roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_roles (user_id, role_id, assigned_at, assigned_by) FROM stdin;
22222222-2222-2222-2222-222222222221	33333333-3333-3333-3333-333333333331	2026-11-26 15:24:30.312197+00	\N
22222222-2222-2222-2222-222222222222	33333333-3333-3333-3333-333333333332	2026-11-26 15:24:30.312197+00	22222222-2222-2222-2222-222222222221
22222222-2222-2222-2222-222222222223	33333333-3333-3333-3333-333333333333	2026-11-26 15:24:30.312197+00	22222222-2222-2222-2222-222222222221
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, enterprise_id, full_name, email, password_hash, phone_number, avatar_url, account_status, email_verified_at, last_login_at, created_at, updated_at) FROM stdin;
22222222-2222-2222-2222-222222222221	11111111-1111-1111-1111-111111111111	John Admin	admin@hrcore.com	$2a$06$HK/qsn/pHMNaOVM3zFBpvupsB0NWi.Jf5Jve9m/.D1yXPL2LZXvnq	+1555000111	\N	ACTIVE	2026-11-26 15:24:30.312197+00	\N	2026-11-26 15:24:30.312197+00	2026-11-26 15:24:30.312197+00
22222222-2222-2222-2222-222222222222	11111111-1111-1111-1111-111111111111	Sarah HR	sarah@hrcore.com	$2a$06$INAXF6b91SoX5.XD/qm9ZeKLOUex5dh2bPkLKqlTnZCx6cjvrv01m	+1555000222	\N	ACTIVE	2026-11-26 15:24:30.312197+00	\N	2026-11-26 15:24:30.312197+00	2026-11-26 15:24:30.312197+00
22222222-2222-2222-2222-222222222223	11111111-1111-1111-1111-111111111111	David Payroll	david@hrcore.com	$2a$06$rIIKx0lZtPGNLrZXbTATaeZLEzb5Cj..XPfenF1NUMwZRzqRjVsH6	+1555000333	\N	ACTIVE	2026-11-26 15:24:30.312197+00	\N	2026-11-26 15:24:30.312197+00	2026-11-26 15:24:30.312197+00
\.


--
-- Name: departments departments_enterprise_id_department_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_enterprise_id_department_name_key UNIQUE (enterprise_id, department_name);


--
-- Name: departments departments_enterprise_id_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_enterprise_id_id_key UNIQUE (enterprise_id, id);


--
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (id);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (id);


--
-- Name: employees employees_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_user_id_key UNIQUE (user_id);


--
-- Name: enterprises enterprises_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enterprises
    ADD CONSTRAINT enterprises_pkey PRIMARY KEY (id);


--
-- Name: payroll_milestones payroll_milestones_payroll_period_id_task_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payroll_milestones
    ADD CONSTRAINT payroll_milestones_payroll_period_id_task_name_key UNIQUE (payroll_period_id, task_name);


--
-- Name: payroll_milestones payroll_milestones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payroll_milestones
    ADD CONSTRAINT payroll_milestones_pkey PRIMARY KEY (id);


--
-- Name: payroll_periods payroll_periods_enterprise_id_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payroll_periods
    ADD CONSTRAINT payroll_periods_enterprise_id_id_key UNIQUE (enterprise_id, id);


--
-- Name: payroll_periods payroll_periods_enterprise_id_period_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payroll_periods
    ADD CONSTRAINT payroll_periods_enterprise_id_period_code_key UNIQUE (enterprise_id, period_code);


--
-- Name: payroll_periods payroll_periods_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payroll_periods
    ADD CONSTRAINT payroll_periods_pkey PRIMARY KEY (id);


--
-- Name: permissions permissions_permission_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_permission_code_key UNIQUE (permission_code);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_id, permission_id);


--
-- Name: roles roles_enterprise_id_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_enterprise_id_id_key UNIQUE (enterprise_id, id);


--
-- Name: roles roles_enterprise_id_role_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_enterprise_id_role_code_key UNIQUE (enterprise_id, role_code);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: user_roles user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_pkey PRIMARY KEY (user_id, role_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_enterprise_id_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_enterprise_id_id_key UNIQUE (enterprise_id, id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_departments_enterprise; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_departments_enterprise ON public.departments USING btree (enterprise_id);


--
-- Name: idx_employees_department; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_employees_department ON public.employees USING btree (department_id);


--
-- Name: idx_employees_enterprise; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_employees_enterprise ON public.employees USING btree (enterprise_id);


--
-- Name: idx_employees_manager; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_employees_manager ON public.employees USING btree (manager_id);


--
-- Name: idx_milestones_period; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_milestones_period ON public.payroll_milestones USING btree (payroll_period_id);


--
-- Name: idx_payroll_enterprise; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payroll_enterprise ON public.payroll_periods USING btree (enterprise_id);


--
-- Name: idx_role_permissions_permission; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_role_permissions_permission ON public.role_permissions USING btree (permission_id);


--
-- Name: idx_roles_enterprise; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_roles_enterprise ON public.roles USING btree (enterprise_id);


--
-- Name: idx_user_roles_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_roles_role ON public.user_roles USING btree (role_id);


--
-- Name: idx_users_enterprise; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_enterprise ON public.users USING btree (enterprise_id);


--
-- Name: departments departments_enterprise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_enterprise_id_fkey FOREIGN KEY (enterprise_id) REFERENCES public.enterprises(id) ON DELETE CASCADE;


--
-- Name: employees employees_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- Name: employees employees_enterprise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_enterprise_id_fkey FOREIGN KEY (enterprise_id) REFERENCES public.enterprises(id) ON DELETE CASCADE;


--
-- Name: employees employees_manager_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES public.employees(id) ON DELETE SET NULL;


--
-- Name: employees employees_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: payroll_milestones payroll_milestones_payroll_period_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payroll_milestones
    ADD CONSTRAINT payroll_milestones_payroll_period_id_fkey FOREIGN KEY (payroll_period_id) REFERENCES public.payroll_periods(id) ON DELETE CASCADE;


--
-- Name: payroll_periods payroll_periods_enterprise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payroll_periods
    ADD CONSTRAINT payroll_periods_enterprise_id_fkey FOREIGN KEY (enterprise_id) REFERENCES public.enterprises(id) ON DELETE CASCADE;


--
-- Name: role_permissions role_permissions_permission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_permission_id_fkey FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: role_permissions role_permissions_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: roles roles_enterprise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_enterprise_id_fkey FOREIGN KEY (enterprise_id) REFERENCES public.enterprises(id) ON DELETE CASCADE;


--
-- Name: user_roles user_roles_assigned_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: user_roles user_roles_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: user_roles user_roles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: users users_enterprise_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_enterprise_id_fkey FOREIGN KEY (enterprise_id) REFERENCES public.enterprises(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict rilg19hP4Dxps1f4nSOd9LioRvq6b4cTEozefBUiVpHja10OF0aYKghr9oMTNlx


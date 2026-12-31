--
-- PostgreSQL database dump
--

\restrict PYpv5dTLJlsRgYCXtLuryab9I93W29Adxv8KO4RGUeACZAfBib0WXEnyUvUe3LC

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
-- Name: account; Type: SCHEMA; Schema: -; Owner: admin
--

CREATE SCHEMA account;


ALTER SCHEMA account OWNER TO admin;

--
-- Name: fin; Type: SCHEMA; Schema: -; Owner: admin
--

CREATE SCHEMA fin;


ALTER SCHEMA fin OWNER TO admin;

--
-- Name: hr; Type: SCHEMA; Schema: -; Owner: admin
--

CREATE SCHEMA hr;


ALTER SCHEMA hr OWNER TO admin;

--
-- Name: oe; Type: SCHEMA; Schema: -; Owner: admin
--

CREATE SCHEMA oe;


ALTER SCHEMA oe OWNER TO admin;

--
-- Name: quiz; Type: SCHEMA; Schema: -; Owner: admin
--

CREATE SCHEMA quiz;


ALTER SCHEMA quiz OWNER TO admin;

--
-- Name: saga; Type: SCHEMA; Schema: -; Owner: admin
--

CREATE SCHEMA saga;


ALTER SCHEMA saga OWNER TO admin;

--
-- Name: set_updated_at(); Type: FUNCTION; Schema: fin; Owner: admin
--

CREATE FUNCTION fin.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION fin.set_updated_at() OWNER TO admin;

--
-- Name: sync_payroll_history_status(); Type: FUNCTION; Schema: fin; Owner: admin
--

CREATE FUNCTION fin.sync_payroll_history_status() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF (TG_OP = 'UPDATE' AND NEW.status IS DISTINCT FROM OLD.status) THEN
        UPDATE fin.payroll_history
        SET
            status = CASE
                        WHEN NEW.status = 'SUCCESS' THEN 'Paid'
                        WHEN NEW.status IN ('FAILED','REJECTED') THEN 'Failed'
                        ELSE status
                     END,
            payment_date = CASE WHEN NEW.status = 'SUCCESS' THEN CURRENT_DATE ELSE payment_date END
        WHERE payroll_id = NEW.payroll_id;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION fin.sync_payroll_history_status() OWNER TO admin;

--
-- Name: sync_transfer_batch_counters(); Type: FUNCTION; Schema: fin; Owner: admin
--

CREATE FUNCTION fin.sync_transfer_batch_counters() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF (TG_OP = 'UPDATE' AND NEW.status IS DISTINCT FROM OLD.status) THEN
        UPDATE fin.payroll_transfer_batches b
        SET
            success_records = (SELECT COUNT(*) FROM fin.payroll_transfer_details WHERE transfer_batch_id = NEW.transfer_batch_id AND status = 'SUCCESS'),
            failed_records   = (SELECT COUNT(*) FROM fin.payroll_transfer_details WHERE transfer_batch_id = NEW.transfer_batch_id AND status IN ('FAILED','REJECTED'))
        WHERE b.transfer_batch_id = NEW.transfer_batch_id;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION fin.sync_transfer_batch_counters() OWNER TO admin;

--
-- Name: set_updated_at(); Type: FUNCTION; Schema: hr; Owner: admin
--

CREATE FUNCTION hr.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION hr.set_updated_at() OWNER TO admin;

--
-- Name: set_updated_at(); Type: FUNCTION; Schema: quiz; Owner: admin
--

CREATE FUNCTION quiz.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION quiz.set_updated_at() OWNER TO admin;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_logs; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.audit_logs (
    log_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    action character varying(50) NOT NULL,
    status character varying(10) NOT NULL,
    ip_address character varying(45),
    user_agent character varying(500),
    detail character varying(1000),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_al_action CHECK (((action)::text = ANY ((ARRAY['LOGIN'::character varying, 'LOGOUT'::character varying, 'REGISTER'::character varying, 'EMAIL_VERIFY'::character varying, 'PASSWORD_RESET'::character varying, 'PASSWORD_CHANGE'::character varying, 'PIN_SETUP'::character varying, 'PIN_VERIFY'::character varying, 'TOKEN_REFRESH'::character varying, 'TOKEN_REVOKE'::character varying, 'ROLE_ASSIGN'::character varying, 'ROLE_REMOVE'::character varying, 'ACCOUNT_LOCK'::character varying, 'ACCOUNT_UNLOCK'::character varying, 'OAUTH_LOGIN'::character varying, 'OAUTH_REGISTER'::character varying, 'OAUTH_LINK'::character varying, 'OAUTH_UNLINK'::character varying, 'OAUTH_TOKEN_EXCHANGE'::character varying, 'OAUTH_CALLBACK_FAILED'::character varying])::text[]))),
    CONSTRAINT ck_al_status CHECK (((status)::text = ANY ((ARRAY['SUCCESS'::character varying, 'FAILED'::character varying, 'BLOCKED'::character varying])::text[])))
);


ALTER TABLE account.audit_logs OWNER TO admin;

--
-- Name: oauth_clients; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.oauth_clients (
    client_id uuid DEFAULT gen_random_uuid() NOT NULL,
    client_name character varying(200) NOT NULL,
    client_key character varying(255) NOT NULL,
    client_secret_hash character varying(255),
    client_type character varying(20) DEFAULT 'CONFIDENTIAL'::character varying NOT NULL,
    allowed_redirect_uris jsonb NOT NULL,
    allowed_scopes character varying(500),
    allowed_grants jsonb DEFAULT '["authorization_code"]'::jsonb NOT NULL,
    access_token_ttl integer DEFAULT 900,
    refresh_token_ttl integer DEFAULT 604800,
    app_description text,
    app_logo_url character varying(500),
    app_website_url character varying(500),
    contact_email character varying(150),
    is_active boolean DEFAULT true NOT NULL,
    is_trusted boolean DEFAULT false NOT NULL,
    created_by uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_oc_type CHECK (((client_type)::text = ANY ((ARRAY['CONFIDENTIAL'::character varying, 'PUBLIC'::character varying])::text[])))
);


ALTER TABLE account.oauth_clients OWNER TO admin;

--
-- Name: TABLE oauth_clients; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON TABLE account.oauth_clients IS 'Third-party applications yang menggunakan sistem sebagai OAuth Authorization Server';


--
-- Name: COLUMN oauth_clients.client_type; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.oauth_clients.client_type IS 'CONFIDENTIAL untuk server app, PUBLIC untuk SPA/mobile yang wajib menggunakan PKCE';


--
-- Name: COLUMN oauth_clients.is_trusted; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.oauth_clients.is_trusted IS 'TRUE berarti consent screen dapat dilewati untuk aplikasi terpercaya';


--
-- Name: oauth_providers; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.oauth_providers (
    provider_id uuid DEFAULT gen_random_uuid() NOT NULL,
    provider_code character varying(30) NOT NULL,
    provider_name character varying(100) NOT NULL,
    client_id character varying(500) NOT NULL,
    client_secret character varying(500) NOT NULL,
    authorization_url character varying(500) NOT NULL,
    token_url character varying(500) NOT NULL,
    userinfo_url character varying(500),
    scope character varying(500) NOT NULL,
    redirect_uri character varying(500) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_oauth_provider_code CHECK (((provider_code)::text = ANY ((ARRAY['google'::character varying, 'github'::character varying, 'facebook'::character varying, 'microsoft'::character varying, 'apple'::character varying, 'linkedin'::character varying])::text[])))
);


ALTER TABLE account.oauth_providers OWNER TO admin;

--
-- Name: TABLE oauth_providers; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON TABLE account.oauth_providers IS 'Master konfigurasi OAuth2 provider';


--
-- Name: COLUMN oauth_providers.client_secret; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.oauth_providers.client_secret IS 'Simpan terenkripsi sebelum masuk database';


--
-- Name: oauth_states; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.oauth_states (
    state_id uuid DEFAULT gen_random_uuid() NOT NULL,
    state_value character varying(255) NOT NULL,
    code_verifier character varying(500),
    code_challenge character varying(500),
    provider_code character varying(30) NOT NULL,
    redirect_after character varying(500),
    device_info character varying(500),
    ip_address character varying(45),
    expires_at timestamp without time zone NOT NULL,
    is_used boolean DEFAULT false NOT NULL,
    used_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    user_id uuid
);


ALTER TABLE account.oauth_states OWNER TO admin;

--
-- Name: TABLE oauth_states; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON TABLE account.oauth_states IS 'Temporary state untuk PKCE dan CSRF protection saat OAuth flow';


--
-- Name: COLUMN oauth_states.state_value; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.oauth_states.state_value IS 'Random state yang dikirim ke provider dan diverifikasi saat callback';


--
-- Name: COLUMN oauth_states.code_verifier; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.oauth_states.code_verifier IS 'PKCE code verifier yang disimpan di server';


--
-- Name: COLUMN oauth_states.code_challenge; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.oauth_states.code_challenge IS 'PKCE BASE64URL SHA256 dari code verifier';


--
-- Name: COLUMN oauth_states.user_id; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.oauth_states.user_id IS 'NULL untuk login/register OAuth; terisi untuk proses link provider';


--
-- Name: otp_codes; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.otp_codes (
    otp_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    otp_hash character varying(255) NOT NULL,
    purpose character varying(30) NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    max_attempts integer DEFAULT 3 NOT NULL,
    is_used boolean DEFAULT false NOT NULL,
    used_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_otp_attempts CHECK ((attempts >= 0)),
    CONSTRAINT ck_otp_purpose CHECK (((purpose)::text = ANY ((ARRAY['EMAIL_VERIFY'::character varying, 'PASSWORD_RESET'::character varying, 'TWO_FACTOR'::character varying, 'PIN_SETUP'::character varying, 'PIN_RESET'::character varying])::text[])))
);


ALTER TABLE account.otp_codes OWNER TO admin;

--
-- Name: permissions; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.permissions (
    permission_id uuid DEFAULT gen_random_uuid() NOT NULL,
    permission_code character varying(100) NOT NULL,
    module character varying(50) NOT NULL,
    action character varying(50) NOT NULL,
    description character varying(255),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE account.permissions OWNER TO admin;

--
-- Name: role_permissions; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.role_permissions (
    role_id uuid NOT NULL,
    permission_id uuid NOT NULL,
    granted_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    granted_by uuid
);


ALTER TABLE account.role_permissions OWNER TO admin;

--
-- Name: roles; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.roles (
    role_id uuid DEFAULT gen_random_uuid() NOT NULL,
    role_code character varying(50) NOT NULL,
    role_name character varying(100) NOT NULL,
    description character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE account.roles OWNER TO admin;

--
-- Name: user_avatars; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.user_avatars (
    avatar_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    storage_key character varying(500) NOT NULL,
    file_url character varying(500) NOT NULL,
    mime_type character varying(50) NOT NULL,
    file_size integer NOT NULL,
    is_active boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp without time zone,
    CONSTRAINT ck_avatar_deleted CHECK (((deleted_at IS NULL) OR (is_active = false))),
    CONSTRAINT ck_avatar_mime CHECK (((mime_type)::text = ANY ((ARRAY['image/jpeg'::character varying, 'image/png'::character varying, 'image/webp'::character varying])::text[]))),
    CONSTRAINT ck_avatar_size CHECK (((file_size > 0) AND (file_size <= 2097152)))
);


ALTER TABLE account.user_avatars OWNER TO admin;

--
-- Name: user_oauth_accounts; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.user_oauth_accounts (
    oauth_account_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    provider_id uuid NOT NULL,
    provider_code character varying(30) NOT NULL,
    provider_user_id character varying(255) NOT NULL,
    provider_username character varying(200),
    provider_email character varying(150),
    provider_name character varying(200),
    provider_avatar_url character varying(500),
    access_token text,
    refresh_token text,
    token_expires_at timestamp without time zone,
    id_token text,
    raw_profile jsonb,
    is_active boolean DEFAULT true NOT NULL,
    last_used_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE account.user_oauth_accounts OWNER TO admin;

--
-- Name: TABLE user_oauth_accounts; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON TABLE account.user_oauth_accounts IS 'Link user internal dengan akun OAuth provider';


--
-- Name: COLUMN user_oauth_accounts.access_token; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.user_oauth_accounts.access_token IS 'Token akses provider. Wajib dienkripsi sebelum disimpan';


--
-- Name: COLUMN user_oauth_accounts.refresh_token; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.user_oauth_accounts.refresh_token IS 'Refresh token provider. Wajib dienkripsi sebelum disimpan';


--
-- Name: COLUMN user_oauth_accounts.raw_profile; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.user_oauth_accounts.raw_profile IS 'Full JSON profile dari provider userinfo endpoint';


--
-- Name: user_roles; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.user_roles (
    user_id uuid NOT NULL,
    role_id uuid NOT NULL,
    assigned_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    assigned_by uuid,
    expires_at timestamp without time zone
);


ALTER TABLE account.user_roles OWNER TO admin;

--
-- Name: user_tokens; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.user_tokens (
    token_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    token_type character varying(20) NOT NULL,
    token_value character varying(500) NOT NULL,
    device_info character varying(255),
    ip_address character varying(45),
    expires_at timestamp without time zone NOT NULL,
    is_revoked boolean DEFAULT false NOT NULL,
    revoked_at timestamp without time zone,
    revoked_by character varying(50),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_ut_type CHECK (((token_type)::text = ANY ((ARRAY['REFRESH'::character varying, 'ACCESS_JTI'::character varying])::text[])))
);


ALTER TABLE account.user_tokens OWNER TO admin;

--
-- Name: users; Type: TABLE; Schema: account; Owner: admin
--

CREATE TABLE account.users (
    user_id uuid DEFAULT gen_random_uuid() NOT NULL,
    username character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    password_hash character varying(255) NOT NULL,
    full_name character varying(200),
    phone_number character varying(20),
    profile_picture_url character varying(500),
    is_active boolean DEFAULT false NOT NULL,
    is_email_verified boolean DEFAULT false NOT NULL,
    email_verified_at timestamp without time zone,
    failed_attempts integer DEFAULT 0 NOT NULL,
    locked_until timestamp without time zone,
    last_login_at timestamp without time zone,
    last_login_ip character varying(45),
    password_reset_token character varying(255),
    password_reset_expires timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp without time zone,
    auth_provider character varying(30) DEFAULT 'local'::character varying,
    has_password boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_users_attempts CHECK ((failed_attempts >= 0))
);


ALTER TABLE account.users OWNER TO admin;

--
-- Name: COLUMN users.auth_provider; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.users.auth_provider IS 'Provider pertama yang digunakan saat register. local berarti email dan password';


--
-- Name: COLUMN users.has_password; Type: COMMENT; Schema: account; Owner: admin
--

COMMENT ON COLUMN account.users.has_password IS 'FALSE berarti user OAuth-only dan belum memiliki password';


--
-- Name: attendances; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.attendances (
    attendance_id integer NOT NULL,
    employee_id integer NOT NULL,
    attendance_date date NOT NULL,
    check_in timestamp without time zone,
    check_out timestamp without time zone,
    status character varying(20),
    notes character varying(255),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE fin.attendances OWNER TO admin;

--
-- Name: attendances_attendance_id_seq; Type: SEQUENCE; Schema: fin; Owner: admin
--

CREATE SEQUENCE fin.attendances_attendance_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE fin.attendances_attendance_id_seq OWNER TO admin;

--
-- Name: attendances_attendance_id_seq; Type: SEQUENCE OWNED BY; Schema: fin; Owner: admin
--

ALTER SEQUENCE fin.attendances_attendance_id_seq OWNED BY fin.attendances.attendance_id;


--
-- Name: bank_api_credentials; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.bank_api_credentials (
    credential_id uuid DEFAULT gen_random_uuid() NOT NULL,
    provider_name character varying(100) NOT NULL,
    base_url character varying(255) NOT NULL,
    client_key character varying(100) NOT NULL,
    client_secret_encrypted text NOT NULL,
    webhook_signing_secret text NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE fin.bank_api_credentials OWNER TO admin;

--
-- Name: business_trip; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.business_trip (
    trip_id integer NOT NULL,
    employee_id integer NOT NULL,
    destination character varying(100) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    purpose character varying(255),
    total_budget numeric(12,2),
    status character varying(20) DEFAULT 'Planned'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_trip_dates CHECK ((end_date >= start_date))
);


ALTER TABLE fin.business_trip OWNER TO admin;

--
-- Name: business_trip_trip_id_seq; Type: SEQUENCE; Schema: fin; Owner: admin
--

CREATE SEQUENCE fin.business_trip_trip_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE fin.business_trip_trip_id_seq OWNER TO admin;

--
-- Name: business_trip_trip_id_seq; Type: SEQUENCE OWNED BY; Schema: fin; Owner: admin
--

ALTER SEQUENCE fin.business_trip_trip_id_seq OWNED BY fin.business_trip.trip_id;


--
-- Name: company_disbursement_accounts; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.company_disbursement_accounts (
    account_id integer NOT NULL,
    department_id integer,
    bank_code character varying(10) NOT NULL,
    account_no character varying(34) NOT NULL,
    account_name character varying(150) NOT NULL,
    is_default boolean DEFAULT false NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE fin.company_disbursement_accounts OWNER TO admin;

--
-- Name: company_disbursement_accounts_account_id_seq; Type: SEQUENCE; Schema: fin; Owner: admin
--

CREATE SEQUENCE fin.company_disbursement_accounts_account_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE fin.company_disbursement_accounts_account_id_seq OWNER TO admin;

--
-- Name: company_disbursement_accounts_account_id_seq; Type: SEQUENCE OWNED BY; Schema: fin; Owner: admin
--

ALTER SEQUENCE fin.company_disbursement_accounts_account_id_seq OWNED BY fin.company_disbursement_accounts.account_id;


--
-- Name: employee_bank_accounts; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.employee_bank_accounts (
    account_id integer NOT NULL,
    employee_id integer NOT NULL,
    bank_code character varying(10) NOT NULL,
    bank_name character varying(100),
    account_no character varying(34) NOT NULL,
    account_name character varying(150) NOT NULL,
    is_primary boolean DEFAULT true NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    verified_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE fin.employee_bank_accounts OWNER TO admin;

--
-- Name: employee_bank_accounts_account_id_seq; Type: SEQUENCE; Schema: fin; Owner: admin
--

CREATE SEQUENCE fin.employee_bank_accounts_account_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE fin.employee_bank_accounts_account_id_seq OWNER TO admin;

--
-- Name: employee_bank_accounts_account_id_seq; Type: SEQUENCE OWNED BY; Schema: fin; Owner: admin
--

ALTER SEQUENCE fin.employee_bank_accounts_account_id_seq OWNED BY fin.employee_bank_accounts.account_id;


--
-- Name: inbound_webhook_log; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.inbound_webhook_log (
    webhook_log_id uuid DEFAULT gen_random_uuid() NOT NULL,
    transfer_batch_id uuid,
    external_event_id character varying(150) NOT NULL,
    event_type character varying(100) NOT NULL,
    payload jsonb NOT NULL,
    signature_received character varying(255) NOT NULL,
    is_signature_valid boolean NOT NULL,
    processing_status character varying(20) DEFAULT 'RECEIVED'::character varying NOT NULL,
    error_message text,
    received_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    processed_at timestamp without time zone,
    CONSTRAINT ck_iwl_status CHECK (((processing_status)::text = ANY ((ARRAY['RECEIVED'::character varying, 'PROCESSED'::character varying, 'IGNORED_DUPLICATE'::character varying, 'INVALID_SIGNATURE'::character varying, 'ERROR'::character varying])::text[])))
);


ALTER TABLE fin.inbound_webhook_log OWNER TO admin;

--
-- Name: overtime; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.overtime (
    overtime_id integer NOT NULL,
    employee_id integer NOT NULL,
    overtime_date date NOT NULL,
    hours numeric(4,2) NOT NULL,
    reason character varying(255),
    status character varying(20) DEFAULT 'Pending'::character varying,
    approved_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT overtime_hours_check CHECK ((hours > (0)::numeric))
);


ALTER TABLE fin.overtime OWNER TO admin;

--
-- Name: overtime_overtime_id_seq; Type: SEQUENCE; Schema: fin; Owner: admin
--

CREATE SEQUENCE fin.overtime_overtime_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE fin.overtime_overtime_id_seq OWNER TO admin;

--
-- Name: overtime_overtime_id_seq; Type: SEQUENCE OWNED BY; Schema: fin; Owner: admin
--

ALTER SEQUENCE fin.overtime_overtime_id_seq OWNED BY fin.overtime.overtime_id;


--
-- Name: payroll_details; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.payroll_details (
    detail_id integer NOT NULL,
    payroll_id integer NOT NULL,
    component_name character varying(100) NOT NULL,
    amount numeric(12,2) NOT NULL,
    component_type character varying(20) NOT NULL,
    description character varying(255),
    CONSTRAINT ck_pd_component_type CHECK (((component_type)::text = ANY ((ARRAY['Earning'::character varying, 'Deduction'::character varying])::text[])))
);


ALTER TABLE fin.payroll_details OWNER TO admin;

--
-- Name: payroll_details_detail_id_seq; Type: SEQUENCE; Schema: fin; Owner: admin
--

CREATE SEQUENCE fin.payroll_details_detail_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE fin.payroll_details_detail_id_seq OWNER TO admin;

--
-- Name: payroll_details_detail_id_seq; Type: SEQUENCE OWNED BY; Schema: fin; Owner: admin
--

ALTER SEQUENCE fin.payroll_details_detail_id_seq OWNED BY fin.payroll_details.detail_id;


--
-- Name: payroll_history; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.payroll_history (
    payroll_id integer NOT NULL,
    employee_id integer NOT NULL,
    run_id uuid,
    period_month smallint NOT NULL,
    period_year integer NOT NULL,
    base_salary numeric(12,2) NOT NULL,
    total_allowance numeric(12,2) DEFAULT 0,
    total_deduction numeric(12,2) DEFAULT 0,
    net_salary numeric(12,2) NOT NULL,
    payment_date date,
    status character varying(20) DEFAULT 'Draft'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_ph_status CHECK (((status)::text = ANY ((ARRAY['Draft'::character varying, 'Paid'::character varying, 'Failed'::character varying, 'Cancelled'::character varying])::text[])))
);


ALTER TABLE fin.payroll_history OWNER TO admin;

--
-- Name: COLUMN payroll_history.run_id; Type: COMMENT; Schema: fin; Owner: admin
--

COMMENT ON COLUMN fin.payroll_history.run_id IS 'FK ke payroll_runs — tahu slip ini bagian dari run mana';


--
-- Name: payroll_history_payroll_id_seq; Type: SEQUENCE; Schema: fin; Owner: admin
--

CREATE SEQUENCE fin.payroll_history_payroll_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE fin.payroll_history_payroll_id_seq OWNER TO admin;

--
-- Name: payroll_history_payroll_id_seq; Type: SEQUENCE OWNED BY; Schema: fin; Owner: admin
--

ALTER SEQUENCE fin.payroll_history_payroll_id_seq OWNED BY fin.payroll_history.payroll_id;


--
-- Name: payroll_runs; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.payroll_runs (
    run_id uuid DEFAULT gen_random_uuid() NOT NULL,
    run_code character varying(30) NOT NULL,
    period_month smallint NOT NULL,
    period_year integer NOT NULL,
    description character varying(255),
    department_id integer,
    run_type character varying(20) DEFAULT 'REGULAR'::character varying NOT NULL,
    status character varying(20) DEFAULT 'DRAFT'::character varying NOT NULL,
    total_employees integer DEFAULT 0,
    total_gross numeric(18,2) DEFAULT 0,
    total_deduction numeric(18,2) DEFAULT 0,
    total_net numeric(18,2) DEFAULT 0,
    total_paid integer DEFAULT 0,
    saga_id uuid,
    started_at timestamp without time zone,
    completed_at timestamp without time zone,
    approved_at timestamp without time zone,
    paid_at timestamp without time zone,
    generated_by integer NOT NULL,
    approved_by integer,
    cancelled_by integer,
    cancel_reason text,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_pr_month CHECK (((period_month >= 1) AND (period_month <= 12))),
    CONSTRAINT ck_pr_status CHECK (((status)::text = ANY ((ARRAY['DRAFT'::character varying, 'PROCESSING'::character varying, 'REVIEW'::character varying, 'APPROVED'::character varying, 'PAID'::character varying, 'PAID_WITH_EXCEPTION'::character varying, 'CANCELLED'::character varying])::text[]))),
    CONSTRAINT ck_pr_type CHECK (((run_type)::text = ANY ((ARRAY['REGULAR'::character varying, 'THR'::character varying, 'BONUS'::character varying, 'CORRECTION'::character varying])::text[])))
);


ALTER TABLE fin.payroll_runs OWNER TO admin;

--
-- Name: TABLE payroll_runs; Type: COMMENT; Schema: fin; Owner: admin
--

COMMENT ON TABLE fin.payroll_runs IS 'Parent table satu periode payroll — satu record per bulan per tipe per department';


--
-- Name: COLUMN payroll_runs.department_id; Type: COMMENT; Schema: fin; Owner: admin
--

COMMENT ON COLUMN fin.payroll_runs.department_id IS 'NULL = generate semua department sekaligus';


--
-- Name: COLUMN payroll_runs.run_type; Type: COMMENT; Schema: fin; Owner: admin
--

COMMENT ON COLUMN fin.payroll_runs.run_type IS 'REGULAR=bulanan, THR=hari raya, BONUS=tahunan, CORRECTION=koreksi';


--
-- Name: COLUMN payroll_runs.saga_id; Type: COMMENT; Schema: fin; Owner: admin
--

COMMENT ON COLUMN fin.payroll_runs.saga_id IS 'Link ke saga_instances untuk tracking workflow generate payroll';


--
-- Name: payroll_transfer_batches; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.payroll_transfer_batches (
    transfer_batch_id uuid DEFAULT gen_random_uuid() NOT NULL,
    run_id uuid NOT NULL,
    saga_id uuid,
    external_ref_no character varying(100) NOT NULL,
    bank_batch_id uuid,
    source_account_no character varying(34) NOT NULL,
    file_checksum character varying(128),
    total_records integer DEFAULT 0 NOT NULL,
    total_amount numeric(18,2) DEFAULT 0 NOT NULL,
    success_records integer DEFAULT 0 NOT NULL,
    failed_records integer DEFAULT 0 NOT NULL,
    status character varying(20) DEFAULT 'CREATED'::character varying NOT NULL,
    failure_reason text,
    sent_at timestamp without time zone,
    last_status_check_at timestamp without time zone,
    completed_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_ptb_status CHECK (((status)::text = ANY ((ARRAY['CREATED'::character varying, 'SENT'::character varying, 'PROCESSING'::character varying, 'PARTIALLY_COMPLETED'::character varying, 'COMPLETED'::character varying, 'FAILED'::character varying])::text[])))
);


ALTER TABLE fin.payroll_transfer_batches OWNER TO admin;

--
-- Name: payroll_transfer_details; Type: TABLE; Schema: fin; Owner: admin
--

CREATE TABLE fin.payroll_transfer_details (
    transfer_detail_id uuid DEFAULT gen_random_uuid() NOT NULL,
    transfer_batch_id uuid NOT NULL,
    payroll_id integer NOT NULL,
    employee_id integer NOT NULL,
    dest_bank_code character varying(10) NOT NULL,
    dest_account_no character varying(34) NOT NULL,
    dest_account_name character varying(150),
    amount numeric(18,2) NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    response_code character varying(20),
    response_message character varying(255),
    bank_transaction_ref character varying(100),
    processed_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_ptd_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'SUCCESS'::character varying, 'FAILED'::character varying, 'REJECTED'::character varying])::text[]))),
    CONSTRAINT payroll_transfer_details_amount_check CHECK ((amount > (0)::numeric))
);


ALTER TABLE fin.payroll_transfer_details OWNER TO admin;

--
-- Name: countries; Type: TABLE; Schema: hr; Owner: admin
--

CREATE TABLE hr.countries (
    country_id character(2) NOT NULL,
    country_name character varying(40),
    region_id integer NOT NULL
);


ALTER TABLE hr.countries OWNER TO admin;

--
-- Name: departments; Type: TABLE; Schema: hr; Owner: admin
--

CREATE TABLE hr.departments (
    department_id integer NOT NULL,
    department_name character varying(30) NOT NULL,
    location_id integer
);


ALTER TABLE hr.departments OWNER TO admin;

--
-- Name: departments_department_id_seq; Type: SEQUENCE; Schema: hr; Owner: admin
--

CREATE SEQUENCE hr.departments_department_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hr.departments_department_id_seq OWNER TO admin;

--
-- Name: departments_department_id_seq; Type: SEQUENCE OWNED BY; Schema: hr; Owner: admin
--

ALTER SEQUENCE hr.departments_department_id_seq OWNED BY hr.departments.department_id;


--
-- Name: dependents; Type: TABLE; Schema: hr; Owner: admin
--

CREATE TABLE hr.dependents (
    dependent_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    relationship character varying(25) NOT NULL,
    employee_id integer NOT NULL
);


ALTER TABLE hr.dependents OWNER TO admin;

--
-- Name: dependents_dependent_id_seq; Type: SEQUENCE; Schema: hr; Owner: admin
--

CREATE SEQUENCE hr.dependents_dependent_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hr.dependents_dependent_id_seq OWNER TO admin;

--
-- Name: dependents_dependent_id_seq; Type: SEQUENCE OWNED BY; Schema: hr; Owner: admin
--

ALTER SEQUENCE hr.dependents_dependent_id_seq OWNED BY hr.dependents.dependent_id;


--
-- Name: employee_bank_accounts; Type: TABLE; Schema: hr; Owner: admin
--

CREATE TABLE hr.employee_bank_accounts (
    bank_account_id integer NOT NULL,
    employee_id integer NOT NULL,
    bank_name character varying(50) NOT NULL,
    bank_code character varying(10),
    account_number character varying(34) NOT NULL,
    account_holder_name character varying(100) NOT NULL,
    is_primary boolean DEFAULT true NOT NULL,
    is_verified boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE hr.employee_bank_accounts OWNER TO admin;

--
-- Name: employee_bank_accounts_bank_account_id_seq; Type: SEQUENCE; Schema: hr; Owner: admin
--

CREATE SEQUENCE hr.employee_bank_accounts_bank_account_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hr.employee_bank_accounts_bank_account_id_seq OWNER TO admin;

--
-- Name: employee_bank_accounts_bank_account_id_seq; Type: SEQUENCE OWNED BY; Schema: hr; Owner: admin
--

ALTER SEQUENCE hr.employee_bank_accounts_bank_account_id_seq OWNED BY hr.employee_bank_accounts.bank_account_id;


--
-- Name: employee_photos; Type: TABLE; Schema: hr; Owner: admin
--

CREATE TABLE hr.employee_photos (
    photo_id uuid DEFAULT gen_random_uuid() NOT NULL,
    employee_id integer NOT NULL,
    storage_key character varying(500) NOT NULL,
    mime_type character varying(50) NOT NULL,
    file_size integer NOT NULL,
    is_current boolean DEFAULT false NOT NULL,
    uploaded_by uuid,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp without time zone,
    CONSTRAINT ck_emp_photo_deleted CHECK (((deleted_at IS NULL) OR (is_current = false))),
    CONSTRAINT ck_emp_photo_mime CHECK (((mime_type)::text = ANY ((ARRAY['image/jpeg'::character varying, 'image/png'::character varying, 'image/webp'::character varying])::text[]))),
    CONSTRAINT ck_emp_photo_size CHECK (((file_size > 0) AND (file_size <= 2097152)))
);


ALTER TABLE hr.employee_photos OWNER TO admin;

--
-- Name: employees; Type: TABLE; Schema: hr; Owner: admin
--

CREATE TABLE hr.employees (
    employee_id integer NOT NULL,
    first_name character varying(20),
    last_name character varying(25) NOT NULL,
    email character varying(100) NOT NULL,
    phone_number character varying(20),
    hire_date date NOT NULL,
    job_id integer NOT NULL,
    salary numeric(8,2) NOT NULL,
    manager_id integer,
    department_id integer,
    employment_status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    employment_type character varying(20) DEFAULT 'PERMANENT'::character varying NOT NULL,
    termination_date date,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    user_id uuid,
    CONSTRAINT ck_employees_salary CHECK ((salary > (0)::numeric)),
    CONSTRAINT ck_employees_status CHECK (((employment_status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'ON_LEAVE'::character varying, 'SUSPENDED'::character varying, 'RESIGNED'::character varying, 'TERMINATED'::character varying])::text[]))),
    CONSTRAINT ck_employees_termination_date CHECK (((termination_date IS NULL) OR (termination_date >= hire_date))),
    CONSTRAINT ck_employees_type CHECK (((employment_type)::text = ANY ((ARRAY['PERMANENT'::character varying, 'CONTRACT'::character varying, 'INTERN'::character varying, 'PROBATION'::character varying])::text[])))
);


ALTER TABLE hr.employees OWNER TO admin;

--
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: hr; Owner: admin
--

CREATE SEQUENCE hr.employees_employee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hr.employees_employee_id_seq OWNER TO admin;

--
-- Name: employees_employee_id_seq; Type: SEQUENCE OWNED BY; Schema: hr; Owner: admin
--

ALTER SEQUENCE hr.employees_employee_id_seq OWNED BY hr.employees.employee_id;


--
-- Name: jobs; Type: TABLE; Schema: hr; Owner: admin
--

CREATE TABLE hr.jobs (
    job_id integer NOT NULL,
    job_title character varying(35) NOT NULL,
    min_salary numeric(8,2),
    max_salary numeric(8,2)
);


ALTER TABLE hr.jobs OWNER TO admin;

--
-- Name: jobs_job_id_seq; Type: SEQUENCE; Schema: hr; Owner: admin
--

CREATE SEQUENCE hr.jobs_job_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hr.jobs_job_id_seq OWNER TO admin;

--
-- Name: jobs_job_id_seq; Type: SEQUENCE OWNED BY; Schema: hr; Owner: admin
--

ALTER SEQUENCE hr.jobs_job_id_seq OWNED BY hr.jobs.job_id;


--
-- Name: locations; Type: TABLE; Schema: hr; Owner: admin
--

CREATE TABLE hr.locations (
    location_id integer NOT NULL,
    street_address character varying(40),
    postal_code character varying(12),
    city character varying(30) NOT NULL,
    state_province character varying(25),
    country_id character(2) NOT NULL
);


ALTER TABLE hr.locations OWNER TO admin;

--
-- Name: locations_location_id_seq; Type: SEQUENCE; Schema: hr; Owner: admin
--

CREATE SEQUENCE hr.locations_location_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hr.locations_location_id_seq OWNER TO admin;

--
-- Name: locations_location_id_seq; Type: SEQUENCE OWNED BY; Schema: hr; Owner: admin
--

ALTER SEQUENCE hr.locations_location_id_seq OWNED BY hr.locations.location_id;


--
-- Name: regions; Type: TABLE; Schema: hr; Owner: admin
--

CREATE TABLE hr.regions (
    region_id integer NOT NULL,
    region_name character varying(25)
);


ALTER TABLE hr.regions OWNER TO admin;

--
-- Name: regions_region_id_seq; Type: SEQUENCE; Schema: hr; Owner: admin
--

CREATE SEQUENCE hr.regions_region_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE hr.regions_region_id_seq OWNER TO admin;

--
-- Name: regions_region_id_seq; Type: SEQUENCE OWNED BY; Schema: hr; Owner: admin
--

ALTER SEQUENCE hr.regions_region_id_seq OWNED BY hr.regions.region_id;


--
-- Name: customer_mapping; Type: TABLE; Schema: oe; Owner: admin
--

CREATE TABLE oe.customer_mapping (
    customer_id integer NOT NULL,
    location_id integer,
    country_id character varying(2)
);


ALTER TABLE oe.customer_mapping OWNER TO admin;

--
-- Name: customers; Type: TABLE; Schema: oe; Owner: admin
--

CREATE TABLE oe.customers (
    customer_id integer NOT NULL,
    cust_first_name character varying(20) NOT NULL,
    cust_last_name character varying(25) NOT NULL,
    phone_number character varying(25),
    cust_email character varying(100),
    account_mgr_id integer,
    credit_limit numeric(9,2),
    date_of_birth date,
    marital_status character varying(20),
    gender character(1),
    income_level character varying(20),
    location_id integer
);


ALTER TABLE oe.customers OWNER TO admin;

--
-- Name: customers_customer_id_seq; Type: SEQUENCE; Schema: oe; Owner: admin
--

CREATE SEQUENCE oe.customers_customer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE oe.customers_customer_id_seq OWNER TO admin;

--
-- Name: customers_customer_id_seq; Type: SEQUENCE OWNED BY; Schema: oe; Owner: admin
--

ALTER SEQUENCE oe.customers_customer_id_seq OWNED BY oe.customers.customer_id;


--
-- Name: inventories; Type: TABLE; Schema: oe; Owner: admin
--

CREATE TABLE oe.inventories (
    product_id integer NOT NULL,
    warehouse_id integer NOT NULL,
    quantity_on_hand integer DEFAULT 0 NOT NULL
);


ALTER TABLE oe.inventories OWNER TO admin;

--
-- Name: order_items; Type: TABLE; Schema: oe; Owner: admin
--

CREATE TABLE oe.order_items (
    order_id integer NOT NULL,
    line_item_id integer NOT NULL,
    product_id integer NOT NULL,
    unit_price numeric(8,2) NOT NULL,
    quantity integer DEFAULT 1 NOT NULL
);


ALTER TABLE oe.order_items OWNER TO admin;

--
-- Name: orders; Type: TABLE; Schema: oe; Owner: admin
--

CREATE TABLE oe.orders (
    order_id integer NOT NULL,
    order_date timestamp with time zone NOT NULL,
    order_mode character varying(8),
    customer_id integer NOT NULL,
    order_status integer,
    order_total numeric(8,2),
    sales_rep_id integer,
    promotion_id integer,
    CONSTRAINT orders_order_mode_check CHECK (((order_mode)::text = ANY ((ARRAY['direct'::character varying, 'online'::character varying])::text[]))),
    CONSTRAINT orders_order_status_check CHECK (((order_status >= 0) AND (order_status <= 10)))
);


ALTER TABLE oe.orders OWNER TO admin;

--
-- Name: orders_order_id_seq; Type: SEQUENCE; Schema: oe; Owner: admin
--

CREATE SEQUENCE oe.orders_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE oe.orders_order_id_seq OWNER TO admin;

--
-- Name: orders_order_id_seq; Type: SEQUENCE OWNED BY; Schema: oe; Owner: admin
--

ALTER SEQUENCE oe.orders_order_id_seq OWNED BY oe.orders.order_id;


--
-- Name: product_descriptions; Type: TABLE; Schema: oe; Owner: admin
--

CREATE TABLE oe.product_descriptions (
    product_id integer NOT NULL,
    language_id character varying(6) NOT NULL,
    translated_name character varying(50) NOT NULL,
    translated_description character varying(2000) NOT NULL
);


ALTER TABLE oe.product_descriptions OWNER TO admin;

--
-- Name: product_information; Type: TABLE; Schema: oe; Owner: admin
--

CREATE TABLE oe.product_information (
    product_id integer NOT NULL,
    product_name character varying(50) NOT NULL,
    product_description character varying(2000),
    category_id integer NOT NULL,
    weight_class integer,
    warranty_period interval,
    supplier_id integer,
    product_status character varying(20) DEFAULT 'orderable'::character varying,
    list_price numeric(8,2),
    min_price numeric(8,2),
    catalog_url character varying(50)
);


ALTER TABLE oe.product_information OWNER TO admin;

--
-- Name: product_information_product_id_seq; Type: SEQUENCE; Schema: oe; Owner: admin
--

CREATE SEQUENCE oe.product_information_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE oe.product_information_product_id_seq OWNER TO admin;

--
-- Name: product_information_product_id_seq; Type: SEQUENCE OWNED BY; Schema: oe; Owner: admin
--

ALTER SEQUENCE oe.product_information_product_id_seq OWNED BY oe.product_information.product_id;


--
-- Name: warehouses; Type: TABLE; Schema: oe; Owner: admin
--

CREATE TABLE oe.warehouses (
    warehouse_id integer NOT NULL,
    warehouse_name character varying(35),
    location_id integer,
    warehouse_spec xml
);


ALTER TABLE oe.warehouses OWNER TO admin;

--
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE; Schema: oe; Owner: admin
--

CREATE SEQUENCE oe.warehouses_warehouse_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE oe.warehouses_warehouse_id_seq OWNER TO admin;

--
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE OWNED BY; Schema: oe; Owner: admin
--

ALTER SEQUENCE oe.warehouses_warehouse_id_seq OWNED BY oe.warehouses.warehouse_id;


--
-- Name: countries; Type: TABLE; Schema: quiz; Owner: admin
--

CREATE TABLE quiz.countries (
    country_id character(2) NOT NULL,
    country_name character varying(40),
    region_id integer NOT NULL
);


ALTER TABLE quiz.countries OWNER TO admin;

--
-- Name: departments; Type: TABLE; Schema: quiz; Owner: admin
--

CREATE TABLE quiz.departments (
    department_id integer NOT NULL,
    department_name character varying(30) NOT NULL,
    location_id integer
);


ALTER TABLE quiz.departments OWNER TO admin;

--
-- Name: departments_department_id_seq; Type: SEQUENCE; Schema: quiz; Owner: admin
--

CREATE SEQUENCE quiz.departments_department_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE quiz.departments_department_id_seq OWNER TO admin;

--
-- Name: departments_department_id_seq; Type: SEQUENCE OWNED BY; Schema: quiz; Owner: admin
--

ALTER SEQUENCE quiz.departments_department_id_seq OWNED BY quiz.departments.department_id;


--
-- Name: dependents; Type: TABLE; Schema: quiz; Owner: admin
--

CREATE TABLE quiz.dependents (
    dependent_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    relationship character varying(25) NOT NULL,
    employee_id integer NOT NULL
);


ALTER TABLE quiz.dependents OWNER TO admin;

--
-- Name: dependents_dependent_id_seq; Type: SEQUENCE; Schema: quiz; Owner: admin
--

CREATE SEQUENCE quiz.dependents_dependent_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE quiz.dependents_dependent_id_seq OWNER TO admin;

--
-- Name: dependents_dependent_id_seq; Type: SEQUENCE OWNED BY; Schema: quiz; Owner: admin
--

ALTER SEQUENCE quiz.dependents_dependent_id_seq OWNED BY quiz.dependents.dependent_id;


--
-- Name: employee_bank_accounts; Type: TABLE; Schema: quiz; Owner: admin
--

CREATE TABLE quiz.employee_bank_accounts (
    bank_account_id integer NOT NULL,
    employee_id integer NOT NULL,
    bank_name character varying(50) NOT NULL,
    bank_code character varying(10),
    account_number character varying(34) NOT NULL,
    account_holder_name character varying(100) NOT NULL,
    is_primary boolean DEFAULT true NOT NULL,
    is_verified boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE quiz.employee_bank_accounts OWNER TO admin;

--
-- Name: employee_bank_accounts_bank_account_id_seq; Type: SEQUENCE; Schema: quiz; Owner: admin
--

CREATE SEQUENCE quiz.employee_bank_accounts_bank_account_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE quiz.employee_bank_accounts_bank_account_id_seq OWNER TO admin;

--
-- Name: employee_bank_accounts_bank_account_id_seq; Type: SEQUENCE OWNED BY; Schema: quiz; Owner: admin
--

ALTER SEQUENCE quiz.employee_bank_accounts_bank_account_id_seq OWNED BY quiz.employee_bank_accounts.bank_account_id;


--
-- Name: employees; Type: TABLE; Schema: quiz; Owner: admin
--

CREATE TABLE quiz.employees (
    employee_id integer NOT NULL,
    first_name character varying(20),
    last_name character varying(25) NOT NULL,
    email character varying(100) NOT NULL,
    phone_number character varying(20),
    hire_date date NOT NULL,
    job_id integer NOT NULL,
    salary numeric(8,2) NOT NULL,
    manager_id integer,
    department_id integer,
    employment_status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    employment_type character varying(20) DEFAULT 'PERMANENT'::character varying NOT NULL,
    termination_date date,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_quiz_employees_salary CHECK ((salary > (0)::numeric)),
    CONSTRAINT ck_quiz_employees_status CHECK (((employment_status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'ON_LEAVE'::character varying, 'SUSPENDED'::character varying, 'RESIGNED'::character varying, 'TERMINATED'::character varying])::text[]))),
    CONSTRAINT ck_quiz_employees_termination_date CHECK (((termination_date IS NULL) OR (termination_date >= hire_date))),
    CONSTRAINT ck_quiz_employees_type CHECK (((employment_type)::text = ANY ((ARRAY['PERMANENT'::character varying, 'CONTRACT'::character varying, 'INTERN'::character varying, 'PROBATION'::character varying])::text[])))
);


ALTER TABLE quiz.employees OWNER TO admin;

--
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: quiz; Owner: admin
--

CREATE SEQUENCE quiz.employees_employee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE quiz.employees_employee_id_seq OWNER TO admin;

--
-- Name: employees_employee_id_seq; Type: SEQUENCE OWNED BY; Schema: quiz; Owner: admin
--

ALTER SEQUENCE quiz.employees_employee_id_seq OWNED BY quiz.employees.employee_id;


--
-- Name: jobs; Type: TABLE; Schema: quiz; Owner: admin
--

CREATE TABLE quiz.jobs (
    job_id integer NOT NULL,
    job_title character varying(35) NOT NULL,
    min_salary numeric(8,2),
    max_salary numeric(8,2)
);


ALTER TABLE quiz.jobs OWNER TO admin;

--
-- Name: jobs_job_id_seq; Type: SEQUENCE; Schema: quiz; Owner: admin
--

CREATE SEQUENCE quiz.jobs_job_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE quiz.jobs_job_id_seq OWNER TO admin;

--
-- Name: jobs_job_id_seq; Type: SEQUENCE OWNED BY; Schema: quiz; Owner: admin
--

ALTER SEQUENCE quiz.jobs_job_id_seq OWNED BY quiz.jobs.job_id;


--
-- Name: locations; Type: TABLE; Schema: quiz; Owner: admin
--

CREATE TABLE quiz.locations (
    location_id integer NOT NULL,
    street_address character varying(40),
    postal_code character varying(12),
    city character varying(30) NOT NULL,
    state_province character varying(25),
    country_id character(2) NOT NULL
);


ALTER TABLE quiz.locations OWNER TO admin;

--
-- Name: locations_location_id_seq; Type: SEQUENCE; Schema: quiz; Owner: admin
--

CREATE SEQUENCE quiz.locations_location_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE quiz.locations_location_id_seq OWNER TO admin;

--
-- Name: locations_location_id_seq; Type: SEQUENCE OWNED BY; Schema: quiz; Owner: admin
--

ALTER SEQUENCE quiz.locations_location_id_seq OWNED BY quiz.locations.location_id;


--
-- Name: regions; Type: TABLE; Schema: quiz; Owner: admin
--

CREATE TABLE quiz.regions (
    region_id integer NOT NULL,
    region_name character varying(25)
);


ALTER TABLE quiz.regions OWNER TO admin;

--
-- Name: regions_region_id_seq; Type: SEQUENCE; Schema: quiz; Owner: admin
--

CREATE SEQUENCE quiz.regions_region_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE quiz.regions_region_id_seq OWNER TO admin;

--
-- Name: regions_region_id_seq; Type: SEQUENCE OWNED BY; Schema: quiz; Owner: admin
--

ALTER SEQUENCE quiz.regions_region_id_seq OWNED BY quiz.regions.region_id;


--
-- Name: kafka_outbox_events; Type: TABLE; Schema: saga; Owner: admin
--

CREATE TABLE saga.kafka_outbox_events (
    event_id uuid DEFAULT gen_random_uuid() NOT NULL,
    saga_id uuid NOT NULL,
    task_id uuid,
    aggregate_type character varying(50) DEFAULT 'PAYROLL'::character varying NOT NULL,
    event_type character varying(100) NOT NULL,
    payload jsonb NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    processed_at timestamp without time zone
);


ALTER TABLE saga.kafka_outbox_events OWNER TO admin;

--
-- Name: saga_instances; Type: TABLE; Schema: saga; Owner: admin
--

CREATE TABLE saga.saga_instances (
    saga_id uuid DEFAULT gen_random_uuid() NOT NULL,
    domain_context character varying(50) NOT NULL,
    reference_id character varying(100) NOT NULL,
    status character varying(20) DEFAULT 'IN_PROGRESS'::character varying NOT NULL,
    current_step_code character varying(50),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_saga_status CHECK (((status)::text = ANY ((ARRAY['IN_PROGRESS'::character varying, 'COMPLETED'::character varying, 'FAILED'::character varying, 'CANCELLED'::character varying])::text[])))
);


ALTER TABLE saga.saga_instances OWNER TO admin;

--
-- Name: saga_task_attempts; Type: TABLE; Schema: saga; Owner: admin
--

CREATE TABLE saga.saga_task_attempts (
    attempt_id uuid DEFAULT gen_random_uuid() NOT NULL,
    task_id uuid NOT NULL,
    attempt_no integer NOT NULL,
    status character varying(20) NOT NULL,
    request_payload jsonb,
    response_payload jsonb,
    http_status integer,
    error_message text,
    started_at timestamp without time zone NOT NULL,
    finished_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_sta_status CHECK (((status)::text = ANY ((ARRAY['SUCCESS'::character varying, 'FAILED'::character varying, 'TIMEOUT'::character varying])::text[])))
);


ALTER TABLE saga.saga_task_attempts OWNER TO admin;

--
-- Name: saga_tasks; Type: TABLE; Schema: saga; Owner: admin
--

CREATE TABLE saga.saga_tasks (
    task_id uuid DEFAULT gen_random_uuid() NOT NULL,
    saga_id uuid NOT NULL,
    task_name character varying(100) NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    assigned_to_emp_id integer,
    started_at timestamp without time zone,
    completed_at timestamp without time zone,
    due_date timestamp without time zone,
    input_payload jsonb,
    output_payload jsonb,
    error_message text,
    retry_count integer DEFAULT 0 NOT NULL,
    last_attempt_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_st_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'IN_PROGRESS'::character varying, 'COMPLETED'::character varying, 'FAILED'::character varying, 'SKIPPED'::character varying])::text[])))
);


ALTER TABLE saga.saga_tasks OWNER TO admin;

--
-- Name: task_definitions; Type: TABLE; Schema: saga; Owner: admin
--

CREATE TABLE saga.task_definitions (
    task_def_id uuid DEFAULT gen_random_uuid() NOT NULL,
    domain_context character varying(50) NOT NULL,
    task_code character varying(50) NOT NULL,
    task_name character varying(100) NOT NULL,
    sequence_order integer NOT NULL,
    task_type character varying(20) NOT NULL,
    assigned_role character varying(50),
    trigger_event character varying(100),
    completion_event character varying(100),
    timeout_hours integer DEFAULT 24,
    is_required boolean DEFAULT true,
    can_skip boolean DEFAULT false,
    retry_count integer DEFAULT 3,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_task_def_type CHECK (((task_type)::text = ANY ((ARRAY['AUTO'::character varying, 'MANUAL'::character varying, 'NOTIF'::character varying, 'INTEGRATION'::character varying])::text[])))
);


ALTER TABLE saga.task_definitions OWNER TO admin;

--
-- Name: attendances attendance_id; Type: DEFAULT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.attendances ALTER COLUMN attendance_id SET DEFAULT nextval('fin.attendances_attendance_id_seq'::regclass);


--
-- Name: business_trip trip_id; Type: DEFAULT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.business_trip ALTER COLUMN trip_id SET DEFAULT nextval('fin.business_trip_trip_id_seq'::regclass);


--
-- Name: company_disbursement_accounts account_id; Type: DEFAULT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.company_disbursement_accounts ALTER COLUMN account_id SET DEFAULT nextval('fin.company_disbursement_accounts_account_id_seq'::regclass);


--
-- Name: employee_bank_accounts account_id; Type: DEFAULT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.employee_bank_accounts ALTER COLUMN account_id SET DEFAULT nextval('fin.employee_bank_accounts_account_id_seq'::regclass);


--
-- Name: overtime overtime_id; Type: DEFAULT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.overtime ALTER COLUMN overtime_id SET DEFAULT nextval('fin.overtime_overtime_id_seq'::regclass);


--
-- Name: payroll_details detail_id; Type: DEFAULT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_details ALTER COLUMN detail_id SET DEFAULT nextval('fin.payroll_details_detail_id_seq'::regclass);


--
-- Name: payroll_history payroll_id; Type: DEFAULT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_history ALTER COLUMN payroll_id SET DEFAULT nextval('fin.payroll_history_payroll_id_seq'::regclass);


--
-- Name: departments department_id; Type: DEFAULT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.departments ALTER COLUMN department_id SET DEFAULT nextval('hr.departments_department_id_seq'::regclass);


--
-- Name: dependents dependent_id; Type: DEFAULT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.dependents ALTER COLUMN dependent_id SET DEFAULT nextval('hr.dependents_dependent_id_seq'::regclass);


--
-- Name: employee_bank_accounts bank_account_id; Type: DEFAULT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employee_bank_accounts ALTER COLUMN bank_account_id SET DEFAULT nextval('hr.employee_bank_accounts_bank_account_id_seq'::regclass);


--
-- Name: employees employee_id; Type: DEFAULT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employees ALTER COLUMN employee_id SET DEFAULT nextval('hr.employees_employee_id_seq'::regclass);


--
-- Name: jobs job_id; Type: DEFAULT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.jobs ALTER COLUMN job_id SET DEFAULT nextval('hr.jobs_job_id_seq'::regclass);


--
-- Name: locations location_id; Type: DEFAULT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.locations ALTER COLUMN location_id SET DEFAULT nextval('hr.locations_location_id_seq'::regclass);


--
-- Name: regions region_id; Type: DEFAULT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.regions ALTER COLUMN region_id SET DEFAULT nextval('hr.regions_region_id_seq'::regclass);


--
-- Name: customers customer_id; Type: DEFAULT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.customers ALTER COLUMN customer_id SET DEFAULT nextval('oe.customers_customer_id_seq'::regclass);


--
-- Name: orders order_id; Type: DEFAULT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.orders ALTER COLUMN order_id SET DEFAULT nextval('oe.orders_order_id_seq'::regclass);


--
-- Name: product_information product_id; Type: DEFAULT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.product_information ALTER COLUMN product_id SET DEFAULT nextval('oe.product_information_product_id_seq'::regclass);


--
-- Name: warehouses warehouse_id; Type: DEFAULT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.warehouses ALTER COLUMN warehouse_id SET DEFAULT nextval('oe.warehouses_warehouse_id_seq'::regclass);


--
-- Name: departments department_id; Type: DEFAULT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.departments ALTER COLUMN department_id SET DEFAULT nextval('quiz.departments_department_id_seq'::regclass);


--
-- Name: dependents dependent_id; Type: DEFAULT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.dependents ALTER COLUMN dependent_id SET DEFAULT nextval('quiz.dependents_dependent_id_seq'::regclass);


--
-- Name: employee_bank_accounts bank_account_id; Type: DEFAULT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.employee_bank_accounts ALTER COLUMN bank_account_id SET DEFAULT nextval('quiz.employee_bank_accounts_bank_account_id_seq'::regclass);


--
-- Name: employees employee_id; Type: DEFAULT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.employees ALTER COLUMN employee_id SET DEFAULT nextval('quiz.employees_employee_id_seq'::regclass);


--
-- Name: jobs job_id; Type: DEFAULT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.jobs ALTER COLUMN job_id SET DEFAULT nextval('quiz.jobs_job_id_seq'::regclass);


--
-- Name: locations location_id; Type: DEFAULT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.locations ALTER COLUMN location_id SET DEFAULT nextval('quiz.locations_location_id_seq'::regclass);


--
-- Name: regions region_id; Type: DEFAULT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.regions ALTER COLUMN region_id SET DEFAULT nextval('quiz.regions_region_id_seq'::regclass);


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.audit_logs (log_id, user_id, action, status, ip_address, user_agent, detail, created_at) FROM stdin;
abf7a02f-137a-4216-8dc0-65dcb863b6a7	87f7f7ef-1db0-41e4-a158-057b190ab2cf	REGISTER	SUCCESS	::1	PostmanRuntime/7.51.1	User diancp registered	2026-12-21 04:30:06.037
cc93e12b-6ae1-4ce4-bd61-15f0fb87af2c	e2881ca1-56d0-43cc-964e-51d70522b5e6	REGISTER	SUCCESS	::1	PostmanRuntime/7.51.1	User lina registered	2026-12-22 01:18:02.112
2a47b866-dae5-4e2a-bd63-a78e521dbdea	e2881ca1-56d0-43cc-964e-51d70522b5e6	EMAIL_VERIFY	SUCCESS	::1	\N	Email berhasil diverifikasi	2026-12-22 01:32:16.327
7df2e76c-9ae9-47a2-af8a-23f6e7bc56fe	e2881ca1-56d0-43cc-964e-51d70522b5e6	LOGIN	SUCCESS	::1	PostmanRuntime/7.51.1	Login dari ::1	2026-12-22 01:32:28.837
0cf19cc4-e479-42d9-b523-2e91c73eefdd	e2881ca1-56d0-43cc-964e-51d70522b5e6	LOGIN	SUCCESS	::1	PostmanRuntime/7.51.1	Login dari ::1	2026-12-23 04:38:20.822
328f1551-fd7a-400e-9715-7c422552dbcd	e2881ca1-56d0-43cc-964e-51d70522b5e6	LOGIN	SUCCESS	::1	PostmanRuntime/7.51.1	Login dari ::1	2026-12-23 04:53:47.183
8e1b67fd-cccb-4388-bcc5-1b3462af1f8f	e2881ca1-56d0-43cc-964e-51d70522b5e6	LOGIN	SUCCESS	::1	PostmanRuntime/7.51.1	Login dari ::1	2026-12-23 04:55:05.832
5c65a005-0c82-4cc3-9d8d-ce73ec330be3	e2881ca1-56d0-43cc-964e-51d70522b5e6	LOGIN	SUCCESS	::1	PostmanRuntime/7.51.1	Login dari ::1	2026-12-23 09:51:21.018
36738b26-23d4-4129-85bc-349d08cb5971	e2881ca1-56d0-43cc-964e-51d70522b5e6	LOGIN	SUCCESS	::1	PostmanRuntime/7.51.1	Login dari ::1	2026-12-23 10:11:08.676
da608657-6b48-4ca5-b762-39c502792f6e	e2881ca1-56d0-43cc-964e-51d70522b5e6	LOGIN	SUCCESS	::1	PostmanRuntime/7.51.1	Login dari ::1	2026-12-23 11:05:11.645
3ee3f201-139b-4ff6-8c19-dee7e2143379	e2881ca1-56d0-43cc-964e-51d70522b5e6	LOGIN	SUCCESS	::1	PostmanRuntime/7.51.1	Login dari ::1	2026-12-28 04:39:17.909
\.


--
-- Data for Name: oauth_clients; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.oauth_clients (client_id, client_name, client_key, client_secret_hash, client_type, allowed_redirect_uris, allowed_scopes, allowed_grants, access_token_ttl, refresh_token_ttl, app_description, app_logo_url, app_website_url, contact_email, is_active, is_trusted, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: oauth_providers; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.oauth_providers (provider_id, provider_code, provider_name, client_id, client_secret, authorization_url, token_url, userinfo_url, scope, redirect_uri, is_active, created_at, updated_at) FROM stdin;
b9d2a550-b87f-4c1e-b97c-e6a6ef0cd343	google	Google	your-google-client-id	your-google-client-secret	https://accounts.google.com/o/oauth2/v2/auth	https://oauth2.googleapis.com/token	https://www.googleapis.com/oauth2/v3/userinfo	openid email profile	http://localhost:3000/api/auth/oauth/google/callback	t	2026-11-29 00:43:04.994033	2026-11-29 00:43:04.994033
62755f37-3750-46e4-ab9b-532e1b87f0c1	github	GitHub	your-github-client-id	your-github-client-secret	https://github.com/login/oauth/authorize	https://github.com/login/oauth/access_token	https://api.github.com/user	read:user user:email	http://localhost:3000/api/auth/oauth/github/callback	t	2026-11-29 00:43:04.994033	2026-11-29 00:43:04.994033
40f37c88-5033-47a9-90a9-d2fa12b75e55	linkedin	LinkedIn	set-in-env	set-in-env	https://www.linkedin.com/oauth/v2/authorization	https://www.linkedin.com/oauth/v2/accessToken	https://api.linkedin.com/v2/userinfo	openid profile email	http://localhost:3000/oauth/linkedin/callback	t	2026-12-21 04:14:53.536453	2026-12-21 04:14:53.536453
\.


--
-- Data for Name: oauth_states; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.oauth_states (state_id, state_value, code_verifier, code_challenge, provider_code, redirect_after, device_info, ip_address, expires_at, is_used, used_at, created_at, user_id) FROM stdin;
\.


--
-- Data for Name: otp_codes; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.otp_codes (otp_id, user_id, otp_hash, purpose, expires_at, attempts, max_attempts, is_used, used_at, created_at) FROM stdin;
e827e555-e19a-4074-9e7b-90f1cf739e96	87f7f7ef-1db0-41e4-a158-057b190ab2cf	$argon2id$v=19$m=19456,t=2,p=1$Dk9j/91DdkMsib+crolBYg$v4v4dqne6opcBczm4/+WKyhl5rG4p6b2XR14ec8jM1g	EMAIL_VERIFY	2026-12-21 04:33:37.713	0	3	f	\N	2026-12-21 04:28:37.734
3b506071-0db0-4252-affa-059e834ce176	e2881ca1-56d0-43cc-964e-51d70522b5e6	$argon2id$v=19$m=19456,t=2,p=1$ePxIoA01g0p1kxNshp6BVA$Yf+i3egGTJ0tGBIyxC5b4kWW5EMxdkpM6MoReGD/Ytg	EMAIL_VERIFY	2026-12-22 01:22:56.603	0	3	t	\N	2026-12-22 01:17:56.997
49b2cc25-f65a-49d9-8dd7-e12164b11f02	e2881ca1-56d0-43cc-964e-51d70522b5e6	$argon2id$v=19$m=19456,t=2,p=1$QuxA/eoBFxtm+OfZbyQRtQ$yO/vQkTK5rKENgm2qF9Z/vwH6pB4G8KqWuopSMXw9io	EMAIL_VERIFY	2026-12-22 01:36:32.168	0	3	t	2026-12-22 01:32:16.171	2026-12-22 01:31:32.226
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.permissions (permission_id, permission_code, module, action, description, created_at) FROM stdin;
1085e9d9-9b34-430d-823b-bf6b1244b773	user:read	USER	READ	Lihat daftar dan detail user	2026-11-29 00:42:42.79545
41aba0e8-4882-4d9c-9063-6ff480205949	user:write	USER	WRITE	Lihat daftar dan detail menus	2026-11-29 00:42:42.79545
973affd1-14ee-4c15-8c94-383998e64262	region:read	REGION	READ	Read region	2026-12-23 02:27:08.609998
44a0d351-4fbf-49bd-90c7-f3c67933c038	country:read	COUNTRY	READ	Read country	2026-12-23 02:27:08.609998
281abd15-da13-4844-aa69-96728b6fb6a1	location:read	LOCATION	READ	Read location	2026-12-23 02:27:08.609998
5678192c-8fbb-4d79-89ff-2e2ade5f1f96	department:read	DEPARTMENT	READ	Read department	2026-12-23 02:27:08.609998
dd7fdcad-2204-4740-b850-d588a89a8293	region:write	REGION	WRITE	Write region	2026-12-23 02:27:08.609998
982d1fa6-c546-4336-b916-263fabd530e4	country:write	COUNTRY	WRITE	Write country	2026-12-23 02:27:08.609998
f7b59b15-89d0-4c24-a409-937d77e75c8f	location:write	LOCATION	WRITE	Write location	2026-12-23 02:27:08.609998
558c63f0-8b84-4f11-a5de-d3893d35f6a8	department:write	DEPARTMENT	WRITE	Write department	2026-12-23 02:27:08.609998
fca474cb-fde5-45f2-8c90-4d1c953c2f16	region:delete	REGION	DELETE	Delete region	2026-12-23 02:27:08.609998
93ac74e6-cb06-48fb-bb28-f140ee750ee0	country:delete	COUNTRY	DELETE	Delete country	2026-12-23 02:27:08.609998
41ed7ab7-89b1-4848-8518-cae4a9837995	location:delete	LOCATION	DELETE	Delete location	2026-12-23 02:27:08.609998
e5ab5f1b-58c3-4fa7-8cab-3b4a2c570e47	department:delete	DEPARTMENT	DELETE	Delete department	2026-12-23 02:27:08.609998
689fb9d7-fc58-4cba-86cb-36ef0391a1aa	employee:read	EMPLOYEE	READ	Lihat data employee	2026-12-29 07:58:50.887228
4c11a255-3040-46ec-934f-7b6614a7831e	employee:write	EMPLOYEE	WRITE	Tambah dan ubah employee	2026-12-29 07:58:50.887228
197bd764-5c7e-44e8-845c-ae0d66c94e55	employee:delete	EMPLOYEE	DELETE	Terminasi employee	2026-12-29 07:58:50.887228
\.


--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.role_permissions (role_id, permission_id, granted_at, granted_by) FROM stdin;
81218977-dbde-4d4f-947b-8b157694c50e	1085e9d9-9b34-430d-823b-bf6b1244b773	2026-12-21 04:14:53.536453	\N
81218977-dbde-4d4f-947b-8b157694c50e	41aba0e8-4882-4d9c-9063-6ff480205949	2026-12-21 04:14:53.536453	\N
7f0cedcf-af19-46af-8c89-86b314934f40	1085e9d9-9b34-430d-823b-bf6b1244b773	2026-12-21 04:14:53.536453	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	973affd1-14ee-4c15-8c94-383998e64262	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	44a0d351-4fbf-49bd-90c7-f3c67933c038	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	281abd15-da13-4844-aa69-96728b6fb6a1	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	5678192c-8fbb-4d79-89ff-2e2ade5f1f96	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	dd7fdcad-2204-4740-b850-d588a89a8293	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	982d1fa6-c546-4336-b916-263fabd530e4	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	f7b59b15-89d0-4c24-a409-937d77e75c8f	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	558c63f0-8b84-4f11-a5de-d3893d35f6a8	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	fca474cb-fde5-45f2-8c90-4d1c953c2f16	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	93ac74e6-cb06-48fb-bb28-f140ee750ee0	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	41ed7ab7-89b1-4848-8518-cae4a9837995	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	e5ab5f1b-58c3-4fa7-8cab-3b4a2c570e47	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	973affd1-14ee-4c15-8c94-383998e64262	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	44a0d351-4fbf-49bd-90c7-f3c67933c038	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	281abd15-da13-4844-aa69-96728b6fb6a1	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	5678192c-8fbb-4d79-89ff-2e2ade5f1f96	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	dd7fdcad-2204-4740-b850-d588a89a8293	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	982d1fa6-c546-4336-b916-263fabd530e4	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	f7b59b15-89d0-4c24-a409-937d77e75c8f	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	558c63f0-8b84-4f11-a5de-d3893d35f6a8	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	fca474cb-fde5-45f2-8c90-4d1c953c2f16	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	93ac74e6-cb06-48fb-bb28-f140ee750ee0	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	41ed7ab7-89b1-4848-8518-cae4a9837995	2026-12-23 02:27:08.609998	\N
81218977-dbde-4d4f-947b-8b157694c50e	e5ab5f1b-58c3-4fa7-8cab-3b4a2c570e47	2026-12-23 02:27:08.609998	\N
7f0cedcf-af19-46af-8c89-86b314934f40	973affd1-14ee-4c15-8c94-383998e64262	2026-12-23 02:27:08.609998	\N
7f0cedcf-af19-46af-8c89-86b314934f40	44a0d351-4fbf-49bd-90c7-f3c67933c038	2026-12-23 02:27:08.609998	\N
7f0cedcf-af19-46af-8c89-86b314934f40	281abd15-da13-4844-aa69-96728b6fb6a1	2026-12-23 02:27:08.609998	\N
7f0cedcf-af19-46af-8c89-86b314934f40	5678192c-8fbb-4d79-89ff-2e2ade5f1f96	2026-12-23 02:27:08.609998	\N
15f731f7-0d70-4586-9076-8a57dcb728af	973affd1-14ee-4c15-8c94-383998e64262	2026-12-23 02:27:08.609998	\N
15f731f7-0d70-4586-9076-8a57dcb728af	44a0d351-4fbf-49bd-90c7-f3c67933c038	2026-12-23 02:27:08.609998	\N
15f731f7-0d70-4586-9076-8a57dcb728af	281abd15-da13-4844-aa69-96728b6fb6a1	2026-12-23 02:27:08.609998	\N
15f731f7-0d70-4586-9076-8a57dcb728af	5678192c-8fbb-4d79-89ff-2e2ade5f1f96	2026-12-23 02:27:08.609998	\N
216a5902-9436-4ef2-a405-e9c5fd6523bf	973affd1-14ee-4c15-8c94-383998e64262	2026-12-23 02:27:08.609998	\N
216a5902-9436-4ef2-a405-e9c5fd6523bf	44a0d351-4fbf-49bd-90c7-f3c67933c038	2026-12-23 02:27:08.609998	\N
216a5902-9436-4ef2-a405-e9c5fd6523bf	281abd15-da13-4844-aa69-96728b6fb6a1	2026-12-23 02:27:08.609998	\N
216a5902-9436-4ef2-a405-e9c5fd6523bf	5678192c-8fbb-4d79-89ff-2e2ade5f1f96	2026-12-23 02:27:08.609998	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	689fb9d7-fc58-4cba-86cb-36ef0391a1aa	2026-12-29 07:58:50.887228	\N
81218977-dbde-4d4f-947b-8b157694c50e	689fb9d7-fc58-4cba-86cb-36ef0391a1aa	2026-12-29 07:58:50.887228	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	4c11a255-3040-46ec-934f-7b6614a7831e	2026-12-29 07:58:50.887228	\N
81218977-dbde-4d4f-947b-8b157694c50e	4c11a255-3040-46ec-934f-7b6614a7831e	2026-12-29 07:58:50.887228	\N
b526d980-2c1f-4918-8362-ab54ae5a2b7a	197bd764-5c7e-44e8-845c-ae0d66c94e55	2026-12-29 07:58:50.887228	\N
81218977-dbde-4d4f-947b-8b157694c50e	197bd764-5c7e-44e8-845c-ae0d66c94e55	2026-12-29 07:58:50.887228	\N
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.roles (role_id, role_code, role_name, description, is_active, created_at, updated_at) FROM stdin;
b526d980-2c1f-4918-8362-ab54ae5a2b7a	SUPER_ADMIN	Super Administrator	Akses penuh ke semua fitur dan konfigurasi sistem	t	2026-11-29 00:42:42.79545	2026-11-29 00:42:42.79545
81218977-dbde-4d4f-947b-8b157694c50e	ADMIN	Administrator	Kelola user, role, dan konfigurasi aplikasi	t	2026-11-29 00:42:42.79545	2026-11-29 00:42:42.79545
7f0cedcf-af19-46af-8c89-86b314934f40	MANAGER	Manager	Approve dan review data — akses read/write sebagian besar modul	t	2026-11-29 00:42:42.79545	2026-11-29 00:42:42.79545
15f731f7-0d70-4586-9076-8a57dcb728af	USER	Regular User	Akses standar — read dan submit data	t	2026-11-29 00:42:42.79545	2026-11-29 00:42:42.79545
216a5902-9436-4ef2-a405-e9c5fd6523bf	VIEWER	Viewer	Read-only — tidak bisa create/edit/delete	t	2026-11-29 00:42:42.79545	2026-11-29 00:42:42.79545
\.


--
-- Data for Name: user_avatars; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.user_avatars (avatar_id, user_id, storage_key, file_url, mime_type, file_size, is_active, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: user_oauth_accounts; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.user_oauth_accounts (oauth_account_id, user_id, provider_id, provider_code, provider_user_id, provider_username, provider_email, provider_name, provider_avatar_url, access_token, refresh_token, token_expires_at, id_token, raw_profile, is_active, last_used_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: user_roles; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.user_roles (user_id, role_id, assigned_at, assigned_by, expires_at) FROM stdin;
87f7f7ef-1db0-41e4-a158-057b190ab2cf	15f731f7-0d70-4586-9076-8a57dcb728af	2026-12-21 04:28:37.542	\N	\N
e2881ca1-56d0-43cc-964e-51d70522b5e6	15f731f7-0d70-4586-9076-8a57dcb728af	2026-12-22 01:17:55.894	\N	\N
\.


--
-- Data for Name: user_tokens; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.user_tokens (token_id, user_id, token_type, token_value, device_info, ip_address, expires_at, is_revoked, revoked_at, revoked_by, created_at) FROM stdin;
a320a410-a1e6-4ff0-adf7-8928856ca2a0	e2881ca1-56d0-43cc-964e-51d70522b5e6	ACCESS_JTI	b021296d-3485-486b-af3a-75059f785d46	\N	::1	2026-12-22 01:47:16	f	\N	\N	2026-12-22 01:32:16.3
7769a1d8-8c3a-45e5-b752-e5b3c8d5011a	e2881ca1-56d0-43cc-964e-51d70522b5e6	REFRESH	567e387c-0b68-4bcf-ac4b-4d7b6c387f60	PostmanRuntime/7.51.1	::1	2026-12-29 01:32:16.3	f	\N	\N	2026-12-22 01:32:16.3
f5a548ae-87b9-417f-a2c0-1a90cb270089	e2881ca1-56d0-43cc-964e-51d70522b5e6	ACCESS_JTI	f26b6e8e-0105-4241-ad31-29acbae7c7e9	\N	::1	2026-12-22 01:47:28	f	\N	\N	2026-12-22 01:32:28.824
a2017597-9818-4909-a736-a952784c6d70	e2881ca1-56d0-43cc-964e-51d70522b5e6	REFRESH	05da624e-52aa-4365-81f5-213e05de9ef9	PostmanRuntime/7.51.1	::1	2026-12-29 01:32:28.824	f	\N	\N	2026-12-22 01:32:28.824
061c15a4-6b53-4f95-95cc-32c42c89cbc9	e2881ca1-56d0-43cc-964e-51d70522b5e6	ACCESS_JTI	6187885f-4766-4e4c-a335-13e864df0470	\N	::1	2026-12-23 04:53:20	f	\N	\N	2026-12-23 04:38:20.748
4900b27e-6db6-420f-b91e-9a7d77cd860a	e2881ca1-56d0-43cc-964e-51d70522b5e6	REFRESH	1b048c83-ddc6-4629-a6f9-eadc8876e48f	PostmanRuntime/7.51.1	::1	2026-12-30 04:38:20.749	f	\N	\N	2026-12-23 04:38:20.75
52389a25-be19-4252-bd9b-b2c2998c9d2f	e2881ca1-56d0-43cc-964e-51d70522b5e6	ACCESS_JTI	072f50f6-3543-45dd-9db9-61f791cf80c7	\N	::1	2026-12-23 05:08:47	f	\N	\N	2026-12-23 04:53:47.05
a730090a-18e0-4b34-b35c-408420e28584	e2881ca1-56d0-43cc-964e-51d70522b5e6	REFRESH	30681571-6d3a-4f0b-bd7f-0f48721aedec	PostmanRuntime/7.51.1	::1	2026-12-30 04:53:47.054	f	\N	\N	2026-12-23 04:53:47.054
416e5f27-1c54-49c5-816e-0dd6b8d71cdc	e2881ca1-56d0-43cc-964e-51d70522b5e6	ACCESS_JTI	2efe7e7f-255b-47c3-be1d-48f09aa4fced	\N	::1	2026-12-23 05:10:05	f	\N	\N	2026-12-23 04:55:05.817
964c24e1-a6a7-4ff3-98c3-ec1ca0010e91	e2881ca1-56d0-43cc-964e-51d70522b5e6	REFRESH	f6ee8357-493a-4038-97e5-6ee2069d4eb3	PostmanRuntime/7.51.1	::1	2026-12-30 04:55:05.817	f	\N	\N	2026-12-23 04:55:05.818
c7ce8e98-4fc5-4321-b825-dcaa99863398	e2881ca1-56d0-43cc-964e-51d70522b5e6	ACCESS_JTI	46e5af3d-9d4d-4c8d-a8bb-766b8237fc8c	\N	::1	2026-12-23 10:06:20	f	\N	\N	2026-12-23 09:51:20.972
a2833b9f-946c-45cb-8193-e61325421d01	e2881ca1-56d0-43cc-964e-51d70522b5e6	REFRESH	e5d70eea-74b3-4482-a066-07ea52b60b7f	PostmanRuntime/7.51.1	::1	2026-12-30 09:51:20.972	f	\N	\N	2026-12-23 09:51:20.973
9179d59c-836c-44ec-a62a-b0cd646d998d	e2881ca1-56d0-43cc-964e-51d70522b5e6	ACCESS_JTI	b810c5bc-ca46-453f-82f4-5edadda07032	\N	::1	2026-12-23 10:26:08	f	\N	\N	2026-12-23 10:11:08.618
8f2dad9e-c35c-4020-b03d-04f816a5a97f	e2881ca1-56d0-43cc-964e-51d70522b5e6	REFRESH	0dc647cf-1059-47ed-bf60-d39d74c29ca5	PostmanRuntime/7.51.1	::1	2026-12-30 10:11:08.618	f	\N	\N	2026-12-23 10:11:08.618
a9fc374e-cabe-4741-b94b-1d028e0bf016	e2881ca1-56d0-43cc-964e-51d70522b5e6	ACCESS_JTI	62a67ef2-f9fa-44f6-b1f2-dc30f210254c	\N	::1	2026-12-23 11:20:11	f	\N	\N	2026-12-23 11:05:11.593
88bdafc7-4f73-45ca-8d44-238035e7a980	e2881ca1-56d0-43cc-964e-51d70522b5e6	REFRESH	84dc7e8c-f8c4-4aee-8e07-b7634d8fba7c	PostmanRuntime/7.51.1	::1	2026-12-30 11:05:11.593	f	\N	\N	2026-12-23 11:05:11.595
1026a4b5-1ddb-4d50-8204-4dda895c391a	e2881ca1-56d0-43cc-964e-51d70522b5e6	ACCESS_JTI	4f52b6cb-f291-4890-a8dc-b93e65cc1ce3	\N	::1	2026-12-28 04:54:17	f	\N	\N	2026-12-28 04:39:17.388
6ecca433-827e-4841-9a8f-b6dadbb4b523	e2881ca1-56d0-43cc-964e-51d70522b5e6	REFRESH	eb3410d7-a672-44f5-ab59-6328b63d7813	PostmanRuntime/7.51.1	::1	2027-01-04 04:39:17.396	f	\N	\N	2026-12-28 04:39:17.412
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: account; Owner: admin
--

COPY account.users (user_id, username, email, password_hash, full_name, phone_number, profile_picture_url, is_active, is_email_verified, email_verified_at, failed_attempts, locked_until, last_login_at, last_login_ip, password_reset_token, password_reset_expires, created_at, updated_at, deleted_at, auth_provider, has_password) FROM stdin;
87f7f7ef-1db0-41e4-a158-057b190ab2cf	diancp	diancp79@gmail.com	$argon2id$v=19$m=65536,t=3,p=1$jf9Ecf4EKFW5mgAzuGkyCA$CltzgMjhhMlTpJFbJCd4yw4MloUNZGjNZRPfP1Djul4	diancp	\N	\N	f	f	\N	0	\N	\N	\N	\N	\N	2026-12-21 04:28:37.478	2026-12-21 04:28:37.478	\N	local	t
e2881ca1-56d0-43cc-964e-51d70522b5e6	lina	tifaamalina2510@gmail.com	$argon2id$v=19$m=65536,t=3,p=1$2KT8k3uhTXslRLgYOEMvGw$OUIcMqpiZfu+biMgc6GPsSEz/qtr4rX91qnTnDU9kiI	amalina	\N	\N	t	t	2026-12-22 01:32:16.184	0	\N	2026-12-28 04:39:15.225	::1	\N	\N	2026-12-22 01:17:55.532	2026-12-28 04:39:15.233	\N	local	t
\.


--
-- Data for Name: attendances; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.attendances (attendance_id, employee_id, attendance_date, check_in, check_out, status, notes, created_at) FROM stdin;
1	100	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
2	101	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
3	102	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
4	103	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
5	104	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
6	105	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
7	106	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
8	107	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
9	108	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
10	109	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
11	110	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
12	111	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
13	112	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
14	113	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
15	114	2026-07-01	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
16	115	2026-07-01	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
17	116	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
18	117	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
19	118	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
20	119	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
21	120	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
22	121	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
23	122	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
24	123	2026-07-01	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
25	126	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
26	145	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
27	146	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
28	176	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
29	177	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
30	178	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
31	179	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
32	192	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
33	193	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
34	200	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
35	201	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
36	202	2026-07-01	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
37	203	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
38	204	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
39	205	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
40	206	2026-07-01	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
41	208	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
42	209	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
43	207	2026-07-01	2026-07-01 08:00:00	2026-07-01 17:00:00	Present	\N	2026-12-29 08:09:52.517717
44	100	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
45	101	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
46	102	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
47	103	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
48	104	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
49	105	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
50	106	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
51	107	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
52	108	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
53	109	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
54	110	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
55	111	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
56	112	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
57	113	2026-07-02	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
58	114	2026-07-02	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
59	115	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
60	116	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
61	117	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
62	118	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
63	119	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
64	120	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
65	121	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
66	122	2026-07-02	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
67	123	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
68	126	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
69	145	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
70	146	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
71	176	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
72	177	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
73	178	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
74	179	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
75	192	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
76	193	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
77	200	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
78	201	2026-07-02	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
79	202	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
80	203	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
81	204	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
82	205	2026-07-02	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
83	206	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
84	208	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
85	209	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
86	207	2026-07-02	2026-07-02 08:00:00	2026-07-02 17:00:00	Present	\N	2026-12-29 08:09:52.517717
87	100	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
88	101	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
89	102	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
90	103	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
91	104	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
92	105	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
93	106	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
94	107	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
95	108	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
96	109	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
97	110	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
98	111	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
99	112	2026-07-03	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
100	113	2026-07-03	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
101	114	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
102	115	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
103	116	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
104	117	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
105	118	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
106	119	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
107	120	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
108	121	2026-07-03	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
109	122	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
110	123	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
111	126	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
112	145	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
113	146	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
114	176	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
115	177	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
116	178	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
117	179	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
118	192	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
119	193	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
120	200	2026-07-03	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
121	201	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
122	202	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
123	203	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
124	204	2026-07-03	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
125	205	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
126	206	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
127	208	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
128	209	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
129	207	2026-07-03	2026-07-03 08:00:00	2026-07-03 17:00:00	Present	\N	2026-12-29 08:09:52.517717
130	100	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
131	101	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
132	102	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
133	103	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
134	104	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
135	105	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
136	106	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
137	107	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
138	108	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
139	109	2026-07-06	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
140	110	2026-07-06	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
141	111	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
142	112	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
143	113	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
144	114	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
145	115	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
146	116	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
147	117	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
148	118	2026-07-06	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
149	119	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
150	120	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
151	121	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
152	122	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
153	123	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
154	126	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
155	145	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
156	146	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
157	176	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
158	177	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
159	178	2026-07-06	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
160	179	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
161	192	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
162	193	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
163	200	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
164	201	2026-07-06	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
165	202	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
166	203	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
167	204	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
168	205	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
169	206	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
170	208	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
171	209	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
172	207	2026-07-06	2026-07-06 08:00:00	2026-07-06 17:00:00	Present	\N	2026-12-29 08:09:52.517717
173	100	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
174	101	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
175	102	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
176	103	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
177	104	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
178	105	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
179	106	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
180	107	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
181	108	2026-07-07	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
182	109	2026-07-07	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
183	110	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
184	111	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
185	112	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
186	113	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
187	114	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
188	115	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
189	116	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
190	117	2026-07-07	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
191	118	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
192	119	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
193	120	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
194	121	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
195	122	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
196	123	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
197	126	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
198	145	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
199	146	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
200	176	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
201	177	2026-07-07	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
202	178	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
203	179	2026-07-07	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
204	192	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
205	193	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
206	200	2026-07-07	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
207	201	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
208	202	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
209	203	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
210	204	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
211	205	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
212	206	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
213	208	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
214	209	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
215	207	2026-07-07	2026-07-07 08:00:00	2026-07-07 17:00:00	Present	\N	2026-12-29 08:09:52.517717
216	100	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
217	101	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
218	102	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
219	103	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
220	104	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
221	105	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
222	106	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
223	107	2026-07-08	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
224	108	2026-07-08	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
225	109	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
226	110	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
227	111	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
228	112	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
229	113	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
230	114	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
231	115	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
232	116	2026-07-08	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
233	117	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
234	118	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
235	119	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
236	120	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
237	121	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
238	122	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
239	123	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
240	126	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
241	145	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
242	146	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
243	176	2026-07-08	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
244	177	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
245	178	2026-07-08	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
246	179	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
247	192	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
248	193	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
249	200	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
250	201	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
251	202	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
252	203	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
253	204	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
254	205	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
255	206	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
256	208	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
257	209	2026-07-08	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
258	207	2026-07-08	2026-07-08 08:00:00	2026-07-08 17:00:00	Present	\N	2026-12-29 08:09:52.517717
259	100	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
260	101	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
261	102	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
262	103	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
263	104	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
264	105	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
265	106	2026-07-09	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
266	107	2026-07-09	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
267	108	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
268	109	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
269	110	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
270	111	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
271	112	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
272	113	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
273	114	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
274	115	2026-07-09	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
275	116	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
276	117	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
277	118	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
278	119	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
279	120	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
280	121	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
281	122	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
282	123	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
283	126	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
284	145	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
285	146	2026-07-09	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
286	176	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
287	177	2026-07-09	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
288	178	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
289	179	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
290	192	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
291	193	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
292	200	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
293	201	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
294	202	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
295	203	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
296	204	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
297	205	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
298	206	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
299	208	2026-07-09	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
300	209	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
301	207	2026-07-09	2026-07-09 08:00:00	2026-07-09 17:00:00	Present	\N	2026-12-29 08:09:52.517717
302	100	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
303	101	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
304	102	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
305	103	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
306	104	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
307	105	2026-07-10	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
308	106	2026-07-10	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
309	107	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
310	108	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
311	109	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
312	110	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
313	111	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
314	112	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
315	113	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
316	114	2026-07-10	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
317	115	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
318	116	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
319	117	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
320	118	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
321	119	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
322	120	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
323	121	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
324	122	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
325	123	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
326	126	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
327	145	2026-07-10	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
328	146	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
329	176	2026-07-10	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
330	177	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
331	178	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
332	179	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
333	192	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
334	193	2026-07-10	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
335	200	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
336	201	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
337	202	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
338	203	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
339	204	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
340	205	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
341	206	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
342	208	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
343	209	2026-07-10	2026-07-10 08:00:00	2026-07-10 17:00:00	Present	\N	2026-12-29 08:09:52.517717
344	207	2026-07-10	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
345	100	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
346	101	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
347	102	2026-07-13	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
348	103	2026-07-13	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
349	104	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
350	105	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
351	106	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
352	107	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
353	108	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
354	109	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
355	110	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
356	111	2026-07-13	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
357	112	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
358	113	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
359	114	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
360	115	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
361	116	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
362	117	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
363	118	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
364	119	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
365	120	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
366	121	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
367	122	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
368	123	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
369	126	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
370	145	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
371	146	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
372	176	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
373	177	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
374	178	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
375	179	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
376	192	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
377	193	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
378	200	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
379	201	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
380	202	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
381	203	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
382	204	2026-07-13	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
383	205	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
384	206	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
385	208	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
386	209	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
387	207	2026-07-13	2026-07-13 08:00:00	2026-07-13 17:00:00	Present	\N	2026-12-29 08:09:52.517717
388	100	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
389	101	2026-07-14	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
390	102	2026-07-14	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
391	103	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
392	104	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
393	105	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
394	106	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
395	107	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
396	108	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
397	109	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
398	110	2026-07-14	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
399	111	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
400	112	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
401	113	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
402	114	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
403	115	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
404	116	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
405	117	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
406	118	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
407	119	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
408	120	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
409	121	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
410	122	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
411	123	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
412	126	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
413	145	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
414	146	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
415	176	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
416	177	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
417	178	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
418	179	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
419	192	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
420	193	2026-07-14	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
421	200	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
422	201	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
423	202	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
424	203	2026-07-14	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
425	204	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
426	205	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
427	206	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
428	208	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
429	209	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
430	207	2026-07-14	2026-07-14 08:00:00	2026-07-14 17:00:00	Present	\N	2026-12-29 08:09:52.517717
431	100	2026-07-15	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
432	101	2026-07-15	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
433	102	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
434	103	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
435	104	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
436	105	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
437	106	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
438	107	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
439	108	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
440	109	2026-07-15	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
441	110	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
442	111	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
443	112	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
444	113	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
445	114	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
446	115	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
447	116	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
448	117	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
449	118	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
450	119	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
451	120	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
452	121	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
453	122	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
454	123	2026-07-15	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
455	126	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
456	145	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
457	146	2026-07-15	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
458	176	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
459	177	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
460	178	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
461	179	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
462	192	2026-07-15	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
463	193	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
464	200	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
465	201	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
466	202	2026-07-15	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
467	203	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
468	204	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
469	205	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
470	206	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
471	208	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
472	209	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
473	207	2026-07-15	2026-07-15 08:00:00	2026-07-15 17:00:00	Present	\N	2026-12-29 08:09:52.517717
474	100	2026-07-16	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
475	101	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
476	102	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
477	103	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
478	104	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
479	105	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
480	106	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
481	107	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
482	108	2026-07-16	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
483	109	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
484	110	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
485	111	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
486	112	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
487	113	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
488	114	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
489	115	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
490	116	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
491	117	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
492	118	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
493	119	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
494	120	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
495	121	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
496	122	2026-07-16	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
497	123	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
498	126	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
499	145	2026-07-16	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
500	146	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
501	176	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
502	177	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
503	178	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
504	179	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
505	192	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
506	193	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
507	200	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
508	201	2026-07-16	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
509	202	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
510	203	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
511	204	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
512	205	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
513	206	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
514	208	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
515	209	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
516	207	2026-07-16	2026-07-16 08:00:00	2026-07-16 17:00:00	Present	\N	2026-12-29 08:09:52.517717
517	100	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
518	101	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
519	102	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
520	103	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
521	104	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
522	105	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
523	106	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
524	107	2026-07-17	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
525	108	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
526	109	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
527	110	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
528	111	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
529	112	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
530	113	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
531	114	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
532	115	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
533	116	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
534	117	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
535	118	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
536	119	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
537	120	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
538	121	2026-07-17	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
539	122	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
540	123	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
541	126	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
542	145	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
543	146	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
544	176	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
545	177	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
546	178	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
547	179	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
548	192	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
549	193	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
550	200	2026-07-17	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
551	201	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
552	202	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
553	203	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
554	204	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
555	205	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
556	206	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
557	208	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
558	209	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
559	207	2026-07-17	2026-07-17 08:00:00	2026-07-17 17:00:00	Present	\N	2026-12-29 08:09:52.517717
560	100	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
561	101	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
562	102	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
563	103	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
564	104	2026-07-20	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
565	105	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
566	106	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
567	107	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
568	108	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
569	109	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
570	110	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
571	111	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
572	112	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
573	113	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
574	114	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
575	115	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
576	116	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
577	117	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
578	118	2026-07-20	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
579	119	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
580	120	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
581	121	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
582	122	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
583	123	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
584	126	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
585	145	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
586	146	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
587	176	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
588	177	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
589	178	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
590	179	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
591	192	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
592	193	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
593	200	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
594	201	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
595	202	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
596	203	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
597	204	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
598	205	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
599	206	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
600	208	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
601	209	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
602	207	2026-07-20	2026-07-20 08:00:00	2026-07-20 17:00:00	Present	\N	2026-12-29 08:09:52.517717
603	100	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
604	101	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
605	102	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
606	103	2026-07-21	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
607	104	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
608	105	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
609	106	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
610	107	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
611	108	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
612	109	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
613	110	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
614	111	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
615	112	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
616	113	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
617	114	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
618	115	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
619	116	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
620	117	2026-07-21	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
621	118	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
622	119	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
623	120	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
624	121	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
625	122	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
626	123	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
627	126	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
628	145	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
629	146	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
630	176	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
631	177	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
632	178	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
633	179	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
634	192	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
635	193	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
636	200	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
637	201	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
638	202	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
639	203	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
640	204	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
641	205	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
642	206	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
643	208	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
644	209	2026-07-21	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
645	207	2026-07-21	2026-07-21 08:00:00	2026-07-21 17:00:00	Present	\N	2026-12-29 08:09:52.517717
646	100	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
647	101	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
648	102	2026-07-22	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
649	103	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
650	104	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
651	105	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
652	106	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
653	107	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
654	108	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
655	109	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
656	110	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
657	111	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
658	112	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
659	113	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
660	114	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
661	115	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
662	116	2026-07-22	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
663	117	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
664	118	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
665	119	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
666	120	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
667	121	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
668	122	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
669	123	2026-07-22	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
670	126	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
671	145	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
672	146	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
673	176	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
674	177	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
675	178	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
676	179	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
677	192	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
678	193	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
679	200	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
680	201	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
681	202	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
682	203	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
683	204	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
684	205	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
685	206	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
686	208	2026-07-22	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
687	209	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
688	207	2026-07-22	2026-07-22 08:00:00	2026-07-22 17:00:00	Present	\N	2026-12-29 08:09:52.517717
689	100	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
690	101	2026-07-23	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
691	102	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
692	103	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
693	104	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
694	105	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
695	106	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
696	107	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
697	108	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
698	109	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
699	110	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
700	111	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
701	112	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
702	113	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
703	114	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
704	115	2026-07-23	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
705	116	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
706	117	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
707	118	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
708	119	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
709	120	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
710	121	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
711	122	2026-07-23	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
712	123	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
713	126	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
714	145	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
715	146	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
716	176	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
717	177	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
718	178	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
719	179	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
720	192	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
721	193	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
722	200	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
723	201	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
724	202	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
725	203	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
726	204	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
727	205	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
728	206	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
729	208	2026-07-23	2026-07-23 08:00:00	2026-07-23 17:00:00	Present	\N	2026-12-29 08:09:52.517717
730	209	2026-07-23	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
731	207	2026-07-23	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
732	100	2026-07-24	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
733	101	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
734	102	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
735	103	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
736	104	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
737	105	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
738	106	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
739	107	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
740	108	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
741	109	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
742	110	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
743	111	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
744	112	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
745	113	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
746	114	2026-07-24	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
747	115	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
748	116	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
749	117	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
750	118	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
751	119	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
752	120	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
753	121	2026-07-24	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
754	122	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
755	123	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
756	126	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
757	145	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
758	146	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
759	176	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
760	177	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
761	178	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
762	179	2026-07-24	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
763	192	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
764	193	2026-07-24	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
765	200	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
766	201	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
767	202	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
768	203	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
769	204	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
770	205	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
771	206	2026-07-24	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
772	208	2026-07-24	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
773	209	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
774	207	2026-07-24	2026-07-24 08:00:00	2026-07-24 17:00:00	Present	\N	2026-12-29 08:09:52.517717
775	100	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
776	101	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
777	102	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
778	103	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
779	104	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
780	105	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
781	106	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
782	107	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
783	108	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
784	109	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
785	110	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
786	111	2026-07-27	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
787	112	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
788	113	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
789	114	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
790	115	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
791	116	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
792	117	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
793	118	2026-07-27	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
794	119	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
795	120	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
796	121	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
797	122	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
798	123	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
799	126	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
800	145	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
801	146	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
802	176	2026-07-27	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
803	177	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
804	178	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
805	179	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
806	192	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
807	193	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
808	200	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
809	201	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
810	202	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
811	203	2026-07-27	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
812	204	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
813	205	2026-07-27	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
814	206	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
815	208	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
816	209	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
817	207	2026-07-27	2026-07-27 08:00:00	2026-07-27 17:00:00	Present	\N	2026-12-29 08:09:52.517717
818	100	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
819	101	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
820	102	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
821	103	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
822	104	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
823	105	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
824	106	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
825	107	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
826	108	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
827	109	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
828	110	2026-07-28	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
829	111	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
830	112	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
831	113	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
832	114	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
833	115	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
834	116	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
835	117	2026-07-28	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
836	118	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
837	119	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
838	120	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
839	121	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
840	122	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
841	123	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
842	126	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
843	145	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
844	146	2026-07-28	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
845	176	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
846	177	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
847	178	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
848	179	2026-07-28	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
849	192	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
850	193	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
851	200	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
852	201	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
853	202	2026-07-28	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
854	203	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
855	204	2026-07-28	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
856	205	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
857	206	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
858	208	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
859	209	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
860	207	2026-07-28	2026-07-28 08:00:00	2026-07-28 17:00:00	Present	\N	2026-12-29 08:09:52.517717
861	100	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
862	101	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
863	102	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
864	103	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
865	104	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
866	105	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
867	106	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
868	107	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
869	108	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
870	109	2026-07-29	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
871	110	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
872	111	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
873	112	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
874	113	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
875	114	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
876	115	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
877	116	2026-07-29	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
878	117	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
879	118	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
880	119	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
881	120	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
882	121	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
883	122	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
884	123	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
885	126	2026-07-29	\N	\N	Alpha	Alpha - auto seed	2026-12-29 08:09:52.517717
886	145	2026-07-29	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
887	146	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
888	176	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
889	177	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
890	178	2026-07-29	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
891	179	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
892	192	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
893	193	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
894	200	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
895	201	2026-07-29	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
896	202	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
897	203	2026-07-29	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
898	204	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
899	205	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
900	206	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
901	208	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
902	209	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
903	207	2026-07-29	2026-07-29 08:00:00	2026-07-29 17:00:00	Present	\N	2026-12-29 08:09:52.517717
904	100	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
905	101	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
906	102	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
907	103	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
908	104	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
909	105	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
910	106	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
911	107	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
912	108	2026-07-30	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
913	109	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
914	110	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
915	111	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
916	112	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
917	113	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
918	114	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
919	115	2026-07-30	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
920	116	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
921	117	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
922	118	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
923	119	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
924	120	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
925	121	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
926	122	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
927	123	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
928	126	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
929	145	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
930	146	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
931	176	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
932	177	2026-07-30	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
933	178	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
934	179	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
935	192	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
936	193	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
937	200	2026-07-30	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
938	201	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
939	202	2026-07-30	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
940	203	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
941	204	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
942	205	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
943	206	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
944	208	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
945	209	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
946	207	2026-07-30	2026-07-30 08:00:00	2026-07-30 17:00:00	Present	\N	2026-12-29 08:09:52.517717
949	102	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
950	103	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
951	104	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
952	105	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
953	106	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
954	107	2026-07-31	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
955	108	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
956	109	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
957	110	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
958	111	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
959	112	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
960	113	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
961	114	2026-07-31	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
962	115	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
963	116	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
948	101	2026-12-28	\N	\N	Sick	Sakit demam	2026-12-29 08:09:52.517717
964	117	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
965	118	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
966	119	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
967	120	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
968	121	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
969	122	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
970	123	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
971	126	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
972	145	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
973	146	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
974	176	2026-07-31	\N	\N	Sick	Sick - auto seed	2026-12-29 08:09:52.517717
975	177	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
976	178	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
977	179	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
978	192	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
979	193	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
980	200	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
981	201	2026-07-31	\N	\N	Leave	Leave - auto seed	2026-12-29 08:09:52.517717
982	202	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
983	203	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
984	204	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
985	205	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
986	206	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
987	208	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
988	209	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
989	207	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	\N	2026-12-29 08:09:52.517717
990	207	2026-12-30	2026-12-30 01:00:00	\N	Present	Attendance normal	2026-12-29 17:49:48.328
991	207	2026-12-31	2026-12-31 01:00:00	2026-12-31 10:00:00	Present	Attendance normal	2026-12-29 17:50:45.036
992	207	2026-01-01	2025-12-31 23:00:00	\N	Present	Attendance normal	2026-12-29 17:51:42.615
993	207	2026-12-02	\N	\N	Sick	Sakit demam	2026-12-29 18:17:16.244
947	100	2026-07-31	2026-07-31 08:00:00	2026-07-31 17:00:00	Present	Koreksi data absensi oleh HR	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: bank_api_credentials; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.bank_api_credentials (credential_id, provider_name, base_url, client_key, client_secret_encrypted, webhook_signing_secret, is_active, created_at, updated_at) FROM stdin;
dfb2690a-0575-4b1f-96cb-22445e789c09	BCA_HOST_TO_HOST	https://sandbox.bca.example.com/api/v1	client_key_bca_dummy	ENC(dummy_secret_bca)	whsec_dummy_bca	t	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
8e0acb4c-17a0-4813-a4df-58759e40f35a	MANDIRI_CASH_MGMT	https://sandbox.mandiri.example.com/api/v1	client_key_mandiri_dummy	ENC(dummy_secret_mandiri)	whsec_dummy_mandiri	t	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: business_trip; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.business_trip (trip_id, employee_id, destination, start_date, end_date, purpose, total_budget, status, created_at) FROM stdin;
1	116	Surabaya	2026-07-05	2026-07-08	Kunjungan klien & presentasi produk	8500000.00	Completed	2026-12-29 08:09:52.517717
2	117	Bandung	2026-07-18	2026-07-19	Pelatihan tim sales regional	3200000.00	Completed	2026-12-29 08:09:52.517717
3	108	Jakarta	2026-08-03	2026-08-04	Rapat koordinasi keuangan pusat	2500000.00	Planned	2026-12-29 08:09:52.517717
4	100	Bali	2026-08-20	2026-08-24	Konferensi teknologi tahunan	15000000.00	Planned	2026-12-29 08:09:52.517717
5	207	Yogyakarta	2027-01-15	2027-01-18	Menghadiri seminar teknologi dan koordinasi dengan klien	5000000.00	Planned	2026-12-29 16:49:53.153
\.


--
-- Data for Name: company_disbursement_accounts; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.company_disbursement_accounts (account_id, department_id, bank_code, account_no, account_name, is_default, is_active, created_at, updated_at) FROM stdin;
1	\N	BCA	2019283746	PT Company Indonesia - Payroll	t	t	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
2	\N	MANDIRI	1234567890	PT Company Indonesia - Payroll Cadangan	f	t	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: employee_bank_accounts; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.employee_bank_accounts (account_id, employee_id, bank_code, bank_name, account_no, account_name, is_primary, is_active, verified_at, created_at, updated_at) FROM stdin;
1	100	BCA	Bank Central Asia	001000791900	Steven King	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
2	101	MANDIRI	Bank Mandiri	001000799819	Neena Kochhar	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
3	102	BNI	Bank Negara Indonesia	001000807738	Lex De Haan	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
4	103	BRI	Bank Rakyat Indonesia	001000815657	Alexander Hunold	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
5	104	BCA	Bank Central Asia	001000823576	Bruce Ernst	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
6	105	MANDIRI	Bank Mandiri	001000831495	David Austin	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
7	106	BNI	Bank Negara Indonesia	001000839414	Valli Pataballa	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
8	107	BRI	Bank Rakyat Indonesia	001000847333	Diana Lorentz	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
9	108	BCA	Bank Central Asia	001000855252	Nancy Greenberg	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
10	109	MANDIRI	Bank Mandiri	001000863171	Daniel Faviet	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
11	110	BNI	Bank Negara Indonesia	001000871090	John Chen	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
12	111	BRI	Bank Rakyat Indonesia	001000879009	Ismael Sciarra	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
13	112	BCA	Bank Central Asia	001000886928	Jose Manuel Urman	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
14	113	MANDIRI	Bank Mandiri	001000894847	Luis Popp	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
15	114	BNI	Bank Negara Indonesia	001000902766	Den Raphaely	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
16	115	BRI	Bank Rakyat Indonesia	001000910685	Alexander Khoo	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
17	116	BCA	Bank Central Asia	001000918604	Shelli Baida	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
18	117	MANDIRI	Bank Mandiri	001000926523	Sigal Tobias	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
19	118	BNI	Bank Negara Indonesia	001000934442	Guy Himuro	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
20	119	BRI	Bank Rakyat Indonesia	001000942361	Karen Colmenares	t	f	\N	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
21	120	BCA	Bank Central Asia	001000950280	Matthew Weiss	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
22	121	MANDIRI	Bank Mandiri	001000958199	Adam Fripp	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
23	122	BNI	Bank Negara Indonesia	001000966118	Payam Kaufling	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
24	123	BRI	Bank Rakyat Indonesia	001000974037	Shanta Vollman	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
25	126	BCA	Bank Central Asia	001000997794	Irene Mikkilineni	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
26	145	MANDIRI	Bank Mandiri	001001148255	John Russell	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
27	146	BNI	Bank Negara Indonesia	001001156174	Karen Partners	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
28	176	BRI	Bank Rakyat Indonesia	001001393744	Jonathon Taylor	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
29	177	BCA	Bank Central Asia	001001401663	Jack Livingston	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
30	178	MANDIRI	Bank Mandiri	001001409582	Kimberely Grant	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
31	179	BNI	Bank Negara Indonesia	001001417501	Charles Johnson	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
32	192	BRI	Bank Rakyat Indonesia	001001520448	Sarah Bell	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
33	193	BCA	Bank Central Asia	001001528367	Britney Everett	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
34	200	MANDIRI	Bank Mandiri	001001583800	Jennifer Whalen	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
35	201	BNI	Bank Negara Indonesia	001001591719	Michael Hartstein	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
36	202	BRI	Bank Rakyat Indonesia	001001599638	Pat Fay	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
37	203	BCA	Bank Central Asia	001001607557	Susan Mavris	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
38	204	MANDIRI	Bank Mandiri	001001615476	Hermann Baer	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
39	205	BNI	Bank Negara Indonesia	001001623395	Shelley Higgins	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
40	206	BRI	Bank Rakyat Indonesia	001001631314	William Gietz	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
41	207	BCA	Bank Central Asia	001001639233	Budi Santoso	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
42	208	MANDIRI	Bank Mandiri	001001647152	Budi Santoso	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
43	209	BNI	Bank Negara Indonesia	001001655071	Budi Santoso	t	t	2026-01-10 09:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: inbound_webhook_log; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.inbound_webhook_log (webhook_log_id, transfer_batch_id, external_event_id, event_type, payload, signature_received, is_signature_valid, processing_status, error_message, received_at, processed_at) FROM stdin;
2ed8f5dc-15f8-4012-bd07-e1a53992663e	c3333333-3333-3333-3333-333333333301	evt-bca-2026-06-001	transfer.batch.completed	{"failed": 0, "status": "COMPLETED", "success": 20, "batch_id": "TRF-2026-06-001"}	sig_dummy_202606	t	PROCESSED	\N	2026-06-25 09:55:00	2026-06-25 10:00:00
e71890ed-f2c0-414f-9eaf-56fef18be7de	c3333333-3333-3333-3333-333333333302	evt-bca-2026-07-001	transfer.batch.partially_completed	{"failed": 1, "status": "PARTIALLY_COMPLETED", "success": 19, "batch_id": "TRF-2026-07-001"}	sig_dummy_202607	t	PROCESSED	\N	2026-07-25 11:20:00	2026-07-25 11:30:00
\.


--
-- Data for Name: overtime; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.overtime (overtime_id, employee_id, overtime_date, hours, reason, status, approved_by, created_at) FROM stdin;
1	102	2026-07-10	3.00	Deploy production menjelang deadline	Approved	100	2026-12-29 08:09:52.517717
2	104	2026-07-14	2.50	Bugfix production incident	Approved	100	2026-12-29 08:09:52.517717
3	110	2026-07-15	4.00	Tutup buku akhir bulan	Approved	100	2026-12-29 08:09:52.517717
4	112	2026-07-22	2.00	Rekonsiliasi laporan keuangan	Pending	\N	2026-12-29 08:09:52.517717
5	106	2026-07-23	1.50	Code review rilis mayor	Rejected	100	2026-12-29 08:09:52.517717
6	100	2026-12-29	2.50	Menyelesaikan pekerjaan project	Pending	\N	2026-12-29 15:15:53.107
7	100	2026-12-29	3.00	Tambahan waktu penyelesaian project	Pending	\N	2026-12-29 15:16:20.357
\.


--
-- Data for Name: payroll_details; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.payroll_details (detail_id, payroll_id, component_name, amount, component_type, description) FROM stdin;
1	1	Gaji Pokok	24000.00	Earning	Gaji pokok bulanan
2	1	Tunjangan Transport & Makan	2400.00	Earning	Tunjangan transport & makan (10% gaji pokok)
3	1	BPJS & PPh21	1920.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
4	2	Gaji Pokok	24000.00	Earning	Gaji pokok bulanan
5	2	Tunjangan Transport & Makan	2400.00	Earning	Tunjangan transport & makan (10% gaji pokok)
6	2	BPJS & PPh21	1920.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
7	3	Gaji Pokok	17000.00	Earning	Gaji pokok bulanan
8	3	Tunjangan Transport & Makan	1700.00	Earning	Tunjangan transport & makan (10% gaji pokok)
9	3	BPJS & PPh21	1360.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
10	4	Gaji Pokok	17000.00	Earning	Gaji pokok bulanan
11	4	Tunjangan Transport & Makan	1700.00	Earning	Tunjangan transport & makan (10% gaji pokok)
12	4	BPJS & PPh21	1360.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
13	5	Gaji Pokok	17000.00	Earning	Gaji pokok bulanan
14	5	Tunjangan Transport & Makan	1700.00	Earning	Tunjangan transport & makan (10% gaji pokok)
15	5	BPJS & PPh21	1360.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
16	6	Gaji Pokok	17000.00	Earning	Gaji pokok bulanan
17	6	Tunjangan Transport & Makan	1700.00	Earning	Tunjangan transport & makan (10% gaji pokok)
18	6	BPJS & PPh21	1360.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
19	7	Gaji Pokok	9000.00	Earning	Gaji pokok bulanan
20	7	Tunjangan Transport & Makan	900.00	Earning	Tunjangan transport & makan (10% gaji pokok)
21	7	BPJS & PPh21	720.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
22	8	Gaji Pokok	9000.00	Earning	Gaji pokok bulanan
23	8	Tunjangan Transport & Makan	900.00	Earning	Tunjangan transport & makan (10% gaji pokok)
24	8	BPJS & PPh21	720.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
25	9	Gaji Pokok	6000.00	Earning	Gaji pokok bulanan
26	9	Tunjangan Transport & Makan	600.00	Earning	Tunjangan transport & makan (10% gaji pokok)
27	9	BPJS & PPh21	480.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
28	10	Gaji Pokok	6000.00	Earning	Gaji pokok bulanan
29	10	Tunjangan Transport & Makan	600.00	Earning	Tunjangan transport & makan (10% gaji pokok)
30	10	BPJS & PPh21	480.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
31	11	Gaji Pokok	4800.00	Earning	Gaji pokok bulanan
32	11	Tunjangan Transport & Makan	480.00	Earning	Tunjangan transport & makan (10% gaji pokok)
33	11	BPJS & PPh21	384.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
34	12	Gaji Pokok	4800.00	Earning	Gaji pokok bulanan
35	12	Tunjangan Transport & Makan	480.00	Earning	Tunjangan transport & makan (10% gaji pokok)
36	12	BPJS & PPh21	384.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
37	13	Gaji Pokok	4800.00	Earning	Gaji pokok bulanan
38	13	Tunjangan Transport & Makan	480.00	Earning	Tunjangan transport & makan (10% gaji pokok)
39	13	BPJS & PPh21	384.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
40	14	Gaji Pokok	4800.00	Earning	Gaji pokok bulanan
41	14	Tunjangan Transport & Makan	480.00	Earning	Tunjangan transport & makan (10% gaji pokok)
42	14	BPJS & PPh21	384.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
43	15	Gaji Pokok	4200.00	Earning	Gaji pokok bulanan
44	15	Tunjangan Transport & Makan	420.00	Earning	Tunjangan transport & makan (10% gaji pokok)
45	15	BPJS & PPh21	336.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
46	16	Gaji Pokok	4200.00	Earning	Gaji pokok bulanan
47	16	Tunjangan Transport & Makan	420.00	Earning	Tunjangan transport & makan (10% gaji pokok)
48	16	BPJS & PPh21	336.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
49	17	Gaji Pokok	12000.00	Earning	Gaji pokok bulanan
50	17	Tunjangan Transport & Makan	1200.00	Earning	Tunjangan transport & makan (10% gaji pokok)
51	17	BPJS & PPh21	960.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
52	18	Gaji Pokok	12000.00	Earning	Gaji pokok bulanan
53	18	Tunjangan Transport & Makan	1200.00	Earning	Tunjangan transport & makan (10% gaji pokok)
54	18	BPJS & PPh21	960.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
55	19	Gaji Pokok	9000.00	Earning	Gaji pokok bulanan
56	19	Tunjangan Transport & Makan	900.00	Earning	Tunjangan transport & makan (10% gaji pokok)
57	19	BPJS & PPh21	720.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
58	20	Gaji Pokok	9000.00	Earning	Gaji pokok bulanan
59	20	Tunjangan Transport & Makan	900.00	Earning	Tunjangan transport & makan (10% gaji pokok)
60	20	BPJS & PPh21	720.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
61	21	Gaji Pokok	8200.00	Earning	Gaji pokok bulanan
62	21	Tunjangan Transport & Makan	820.00	Earning	Tunjangan transport & makan (10% gaji pokok)
63	21	BPJS & PPh21	656.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
64	22	Gaji Pokok	8200.00	Earning	Gaji pokok bulanan
65	22	Tunjangan Transport & Makan	820.00	Earning	Tunjangan transport & makan (10% gaji pokok)
66	22	BPJS & PPh21	656.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
67	23	Gaji Pokok	7700.00	Earning	Gaji pokok bulanan
68	23	Tunjangan Transport & Makan	770.00	Earning	Tunjangan transport & makan (10% gaji pokok)
69	23	BPJS & PPh21	616.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
70	24	Gaji Pokok	7700.00	Earning	Gaji pokok bulanan
71	24	Tunjangan Transport & Makan	770.00	Earning	Tunjangan transport & makan (10% gaji pokok)
72	24	BPJS & PPh21	616.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
73	25	Gaji Pokok	7800.00	Earning	Gaji pokok bulanan
74	25	Tunjangan Transport & Makan	780.00	Earning	Tunjangan transport & makan (10% gaji pokok)
75	25	BPJS & PPh21	624.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
76	26	Gaji Pokok	7800.00	Earning	Gaji pokok bulanan
77	26	Tunjangan Transport & Makan	780.00	Earning	Tunjangan transport & makan (10% gaji pokok)
78	26	BPJS & PPh21	624.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
79	27	Gaji Pokok	6900.00	Earning	Gaji pokok bulanan
80	27	Tunjangan Transport & Makan	690.00	Earning	Tunjangan transport & makan (10% gaji pokok)
81	27	BPJS & PPh21	552.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
82	28	Gaji Pokok	6900.00	Earning	Gaji pokok bulanan
83	28	Tunjangan Transport & Makan	690.00	Earning	Tunjangan transport & makan (10% gaji pokok)
84	28	BPJS & PPh21	552.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
85	29	Gaji Pokok	11000.00	Earning	Gaji pokok bulanan
86	29	Tunjangan Transport & Makan	1100.00	Earning	Tunjangan transport & makan (10% gaji pokok)
87	29	BPJS & PPh21	880.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
88	30	Gaji Pokok	11000.00	Earning	Gaji pokok bulanan
89	30	Tunjangan Transport & Makan	1100.00	Earning	Tunjangan transport & makan (10% gaji pokok)
90	30	BPJS & PPh21	880.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
91	31	Gaji Pokok	3100.00	Earning	Gaji pokok bulanan
92	31	Tunjangan Transport & Makan	310.00	Earning	Tunjangan transport & makan (10% gaji pokok)
93	31	BPJS & PPh21	248.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
94	32	Gaji Pokok	3100.00	Earning	Gaji pokok bulanan
95	32	Tunjangan Transport & Makan	310.00	Earning	Tunjangan transport & makan (10% gaji pokok)
96	32	BPJS & PPh21	248.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
97	33	Gaji Pokok	2900.00	Earning	Gaji pokok bulanan
98	33	Tunjangan Transport & Makan	290.00	Earning	Tunjangan transport & makan (10% gaji pokok)
99	33	BPJS & PPh21	232.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
100	34	Gaji Pokok	2900.00	Earning	Gaji pokok bulanan
101	34	Tunjangan Transport & Makan	290.00	Earning	Tunjangan transport & makan (10% gaji pokok)
102	34	BPJS & PPh21	232.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
103	35	Gaji Pokok	2800.00	Earning	Gaji pokok bulanan
104	35	Tunjangan Transport & Makan	280.00	Earning	Tunjangan transport & makan (10% gaji pokok)
105	35	BPJS & PPh21	224.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
106	36	Gaji Pokok	2800.00	Earning	Gaji pokok bulanan
107	36	Tunjangan Transport & Makan	280.00	Earning	Tunjangan transport & makan (10% gaji pokok)
108	36	BPJS & PPh21	224.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
109	37	Gaji Pokok	2600.00	Earning	Gaji pokok bulanan
110	37	Tunjangan Transport & Makan	260.00	Earning	Tunjangan transport & makan (10% gaji pokok)
111	37	BPJS & PPh21	208.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
112	38	Gaji Pokok	2600.00	Earning	Gaji pokok bulanan
113	38	Tunjangan Transport & Makan	260.00	Earning	Tunjangan transport & makan (10% gaji pokok)
114	38	BPJS & PPh21	208.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
115	39	Gaji Pokok	2500.00	Earning	Gaji pokok bulanan
116	39	Tunjangan Transport & Makan	250.00	Earning	Tunjangan transport & makan (10% gaji pokok)
117	39	BPJS & PPh21	200.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
118	40	Gaji Pokok	2500.00	Earning	Gaji pokok bulanan
119	40	Tunjangan Transport & Makan	250.00	Earning	Tunjangan transport & makan (10% gaji pokok)
120	40	BPJS & PPh21	200.00	Deduction	Potongan BPJS Kesehatan/Ketenagakerjaan & PPh21 (8% gaji pokok)
\.


--
-- Data for Name: payroll_history; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.payroll_history (payroll_id, employee_id, run_id, period_month, period_year, base_salary, total_allowance, total_deduction, net_salary, payment_date, status, created_at, updated_at) FROM stdin;
1	100	b2222222-2222-2222-2222-222222222201	6	2026	24000.00	2400.00	1920.00	24480.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
2	100	b2222222-2222-2222-2222-222222222202	7	2026	24000.00	2400.00	1920.00	24480.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
3	101	b2222222-2222-2222-2222-222222222201	6	2026	17000.00	1700.00	1360.00	17340.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
4	101	b2222222-2222-2222-2222-222222222202	7	2026	17000.00	1700.00	1360.00	17340.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
5	102	b2222222-2222-2222-2222-222222222201	6	2026	17000.00	1700.00	1360.00	17340.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
6	102	b2222222-2222-2222-2222-222222222202	7	2026	17000.00	1700.00	1360.00	17340.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
7	103	b2222222-2222-2222-2222-222222222201	6	2026	9000.00	900.00	720.00	9180.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
8	103	b2222222-2222-2222-2222-222222222202	7	2026	9000.00	900.00	720.00	9180.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
9	104	b2222222-2222-2222-2222-222222222201	6	2026	6000.00	600.00	480.00	6120.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
10	104	b2222222-2222-2222-2222-222222222202	7	2026	6000.00	600.00	480.00	6120.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
11	105	b2222222-2222-2222-2222-222222222201	6	2026	4800.00	480.00	384.00	4896.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
12	105	b2222222-2222-2222-2222-222222222202	7	2026	4800.00	480.00	384.00	4896.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
13	106	b2222222-2222-2222-2222-222222222201	6	2026	4800.00	480.00	384.00	4896.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
14	106	b2222222-2222-2222-2222-222222222202	7	2026	4800.00	480.00	384.00	4896.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
15	107	b2222222-2222-2222-2222-222222222201	6	2026	4200.00	420.00	336.00	4284.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
16	107	b2222222-2222-2222-2222-222222222202	7	2026	4200.00	420.00	336.00	4284.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
17	108	b2222222-2222-2222-2222-222222222201	6	2026	12000.00	1200.00	960.00	12240.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
18	108	b2222222-2222-2222-2222-222222222202	7	2026	12000.00	1200.00	960.00	12240.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
19	109	b2222222-2222-2222-2222-222222222201	6	2026	9000.00	900.00	720.00	9180.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
20	109	b2222222-2222-2222-2222-222222222202	7	2026	9000.00	900.00	720.00	9180.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
21	110	b2222222-2222-2222-2222-222222222201	6	2026	8200.00	820.00	656.00	8364.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
22	110	b2222222-2222-2222-2222-222222222202	7	2026	8200.00	820.00	656.00	8364.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
23	111	b2222222-2222-2222-2222-222222222201	6	2026	7700.00	770.00	616.00	7854.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
24	111	b2222222-2222-2222-2222-222222222202	7	2026	7700.00	770.00	616.00	7854.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
25	112	b2222222-2222-2222-2222-222222222201	6	2026	7800.00	780.00	624.00	7956.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
26	112	b2222222-2222-2222-2222-222222222202	7	2026	7800.00	780.00	624.00	7956.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
27	113	b2222222-2222-2222-2222-222222222201	6	2026	6900.00	690.00	552.00	7038.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
28	113	b2222222-2222-2222-2222-222222222202	7	2026	6900.00	690.00	552.00	7038.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
29	114	b2222222-2222-2222-2222-222222222201	6	2026	11000.00	1100.00	880.00	11220.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
30	114	b2222222-2222-2222-2222-222222222202	7	2026	11000.00	1100.00	880.00	11220.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
31	115	b2222222-2222-2222-2222-222222222201	6	2026	3100.00	310.00	248.00	3162.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
32	115	b2222222-2222-2222-2222-222222222202	7	2026	3100.00	310.00	248.00	3162.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
33	116	b2222222-2222-2222-2222-222222222201	6	2026	2900.00	290.00	232.00	2958.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
34	116	b2222222-2222-2222-2222-222222222202	7	2026	2900.00	290.00	232.00	2958.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
35	117	b2222222-2222-2222-2222-222222222201	6	2026	2800.00	280.00	224.00	2856.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
36	117	b2222222-2222-2222-2222-222222222202	7	2026	2800.00	280.00	224.00	2856.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
37	118	b2222222-2222-2222-2222-222222222201	6	2026	2600.00	260.00	208.00	2652.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
38	118	b2222222-2222-2222-2222-222222222202	7	2026	2600.00	260.00	208.00	2652.00	2026-07-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
39	119	b2222222-2222-2222-2222-222222222201	6	2026	2500.00	250.00	200.00	2550.00	2026-06-28	Paid	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
40	119	b2222222-2222-2222-2222-222222222202	7	2026	2500.00	250.00	200.00	2550.00	\N	Failed	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: payroll_runs; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.payroll_runs (run_id, run_code, period_month, period_year, description, department_id, run_type, status, total_employees, total_gross, total_deduction, total_net, total_paid, saga_id, started_at, completed_at, approved_at, paid_at, generated_by, approved_by, cancelled_by, cancel_reason, notes, created_at, updated_at) FROM stdin;
b2222222-2222-2222-2222-222222222201	PR-2026-06	6	2026	Payroll reguler Juni 2026	\N	REGULAR	PAID	20	210000000.00	16800000.00	214200000.00	20	a1111111-1111-1111-1111-111111111101	2026-06-25 08:00:00	2026-06-25 10:00:00	2026-06-25 09:00:00	2026-06-25 10:00:00	100	100	\N	\N	\N	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
b2222222-2222-2222-2222-222222222202	PR-2026-07	7	2026	Payroll reguler Juli 2026	\N	REGULAR	PAID_WITH_EXCEPTION	20	210000000.00	16800000.00	214200000.00	19	a1111111-1111-1111-1111-111111111102	2026-07-25 08:00:00	2026-07-25 11:30:00	2026-07-25 09:15:00	2026-07-25 11:00:00	100	100	\N	\N	\N	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
b2222222-2222-2222-2222-222222222203	PR-2026-08	8	2026	Payroll reguler Agustus 2026 (sedang berjalan)	\N	REGULAR	PROCESSING	0	0.00	0.00	0.00	0	a1111111-1111-1111-1111-111111111103	2026-08-25 08:00:00	\N	\N	\N	100	\N	\N	\N	\N	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: payroll_transfer_batches; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.payroll_transfer_batches (transfer_batch_id, run_id, saga_id, external_ref_no, bank_batch_id, source_account_no, file_checksum, total_records, total_amount, success_records, failed_records, status, failure_reason, sent_at, last_status_check_at, completed_at, created_at, updated_at) FROM stdin;
c3333333-3333-3333-3333-333333333301	b2222222-2222-2222-2222-222222222201	a1111111-1111-1111-1111-111111111101	TRF-2026-06-001	d4444444-4444-4444-4444-444444444401	2019283746	checksum_dummy_202606	20	214200000.00	20	0	COMPLETED	\N	2026-06-25 09:30:00	2026-06-25 10:00:00	2026-06-25 10:00:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
c3333333-3333-3333-3333-333333333302	b2222222-2222-2222-2222-222222222202	a1111111-1111-1111-1111-111111111102	TRF-2026-07-001	d4444444-4444-4444-4444-444444444402	2019283746	checksum_dummy_202607	20	214200000.00	19	1	PARTIALLY_COMPLETED	1 rekening tujuan tidak aktif (employee resigned)	2026-07-25 10:00:00	2026-07-25 11:30:00	2026-07-25 11:30:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: payroll_transfer_details; Type: TABLE DATA; Schema: fin; Owner: admin
--

COPY fin.payroll_transfer_details (transfer_detail_id, transfer_batch_id, payroll_id, employee_id, dest_bank_code, dest_account_no, dest_account_name, amount, status, response_code, response_message, bank_transaction_ref, processed_at, created_at, updated_at) FROM stdin;
9be7a021-6974-41b1-a9ae-120b6719bddd	c3333333-3333-3333-3333-333333333301	1	100	BCA	001000791900	Steven King	24480.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-100	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
30234f52-4e82-4d80-8341-b69270b21a3e	c3333333-3333-3333-3333-333333333301	3	101	MANDIRI	001000799819	Neena Kochhar	17340.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-101	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
20080273-072f-40e8-9a59-e23a49342804	c3333333-3333-3333-3333-333333333301	5	102	BNI	001000807738	Lex De Haan	17340.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-102	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
946497ca-199f-41f0-987d-465b7f05f7dd	c3333333-3333-3333-3333-333333333301	7	103	BRI	001000815657	Alexander Hunold	9180.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-103	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
68b571fc-766a-4e75-bd6a-543f830ff08d	c3333333-3333-3333-3333-333333333301	9	104	BCA	001000823576	Bruce Ernst	6120.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-104	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
c3ae2168-bf80-4113-ba40-4146c15d5e46	c3333333-3333-3333-3333-333333333301	11	105	MANDIRI	001000831495	David Austin	4896.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-105	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
aa13d7d6-1a10-480a-bb30-6d638f74b9e6	c3333333-3333-3333-3333-333333333301	13	106	BNI	001000839414	Valli Pataballa	4896.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-106	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
b3f35637-0d8e-4f5e-9ba1-ac5c8fd8ac02	c3333333-3333-3333-3333-333333333301	15	107	BRI	001000847333	Diana Lorentz	4284.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-107	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
19fab500-ea87-49e3-92ab-df28fe21f389	c3333333-3333-3333-3333-333333333301	17	108	BCA	001000855252	Nancy Greenberg	12240.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-108	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
f01cdfbc-afe4-4706-90a6-76b9ee874b95	c3333333-3333-3333-3333-333333333301	19	109	MANDIRI	001000863171	Daniel Faviet	9180.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-109	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
7b2ee18e-3c86-4674-8775-5455863c7246	c3333333-3333-3333-3333-333333333301	21	110	BNI	001000871090	John Chen	8364.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-110	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
6e72100a-ba5e-4eef-bf80-4f3f3f25f731	c3333333-3333-3333-3333-333333333301	23	111	BRI	001000879009	Ismael Sciarra	7854.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-111	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
dada5af8-a4c1-44fc-9242-e909982fdf2b	c3333333-3333-3333-3333-333333333301	25	112	BCA	001000886928	Jose Manuel Urman	7956.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-112	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
485905bc-7f56-426e-a08f-859cb82f96f7	c3333333-3333-3333-3333-333333333301	27	113	MANDIRI	001000894847	Luis Popp	7038.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-113	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
38885350-81b3-46f2-903d-429bb267bccd	c3333333-3333-3333-3333-333333333301	29	114	BNI	001000902766	Den Raphaely	11220.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-114	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
9c09a2f4-789d-4f9e-a89d-2dc5824c1ed0	c3333333-3333-3333-3333-333333333301	31	115	BRI	001000910685	Alexander Khoo	3162.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-115	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
9d67f242-f1f8-48e2-ae4a-bd73b9bd453a	c3333333-3333-3333-3333-333333333301	33	116	BCA	001000918604	Shelli Baida	2958.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-116	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
a2afdd59-a560-4b1c-a7b2-130753dc1024	c3333333-3333-3333-3333-333333333301	35	117	MANDIRI	001000926523	Sigal Tobias	2856.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-117	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
1e98099d-4379-41a9-aa6a-3dcaca301d7e	c3333333-3333-3333-3333-333333333301	37	118	BNI	001000934442	Guy Himuro	2652.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-118	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
4db50d21-f30c-447e-82e1-32108a619ded	c3333333-3333-3333-3333-333333333301	39	119	BRI	001000942361	Karen Colmenares	2550.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-06-119	2026-06-25 09:45:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
96d8eb81-87dc-4636-93c8-e37a526d3762	c3333333-3333-3333-3333-333333333302	2	100	BCA	001000791900	Steven King	24480.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-100	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
efd29199-dedf-4107-8298-47af80954a6b	c3333333-3333-3333-3333-333333333302	4	101	MANDIRI	001000799819	Neena Kochhar	17340.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-101	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
ac5e7188-f357-4a6f-85f1-d22ac30cb9d8	c3333333-3333-3333-3333-333333333302	6	102	BNI	001000807738	Lex De Haan	17340.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-102	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
78b822a1-101a-4033-84ec-247fc4df686b	c3333333-3333-3333-3333-333333333302	8	103	BRI	001000815657	Alexander Hunold	9180.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-103	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
b883137f-ae55-4939-bafb-6ba3b317c77d	c3333333-3333-3333-3333-333333333302	10	104	BCA	001000823576	Bruce Ernst	6120.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-104	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
577fc946-ccde-44b3-a1f3-6eb791945009	c3333333-3333-3333-3333-333333333302	12	105	MANDIRI	001000831495	David Austin	4896.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-105	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
1b7ee636-d692-4b96-8068-96919c3ddd5d	c3333333-3333-3333-3333-333333333302	14	106	BNI	001000839414	Valli Pataballa	4896.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-106	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
65e0d561-1e0f-4b77-b13a-edb98ade73f3	c3333333-3333-3333-3333-333333333302	16	107	BRI	001000847333	Diana Lorentz	4284.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-107	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
5fb27c07-2d83-44f2-b01a-36c48ecab058	c3333333-3333-3333-3333-333333333302	18	108	BCA	001000855252	Nancy Greenberg	12240.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-108	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
6ef31cd2-235a-4035-9ed0-fc9b6f043eb4	c3333333-3333-3333-3333-333333333302	20	109	MANDIRI	001000863171	Daniel Faviet	9180.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-109	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
9a637a02-02ba-4afc-a862-8160dffac0d5	c3333333-3333-3333-3333-333333333302	22	110	BNI	001000871090	John Chen	8364.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-110	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
584aa505-ca3d-4453-988c-5f6813959655	c3333333-3333-3333-3333-333333333302	24	111	BRI	001000879009	Ismael Sciarra	7854.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-111	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
add6e553-977a-43af-8428-9d47fdab65b2	c3333333-3333-3333-3333-333333333302	26	112	BCA	001000886928	Jose Manuel Urman	7956.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-112	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
de2e45c3-8100-49f2-b1a2-e3b61cdc5b2e	c3333333-3333-3333-3333-333333333302	28	113	MANDIRI	001000894847	Luis Popp	7038.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-113	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
3d5e40c8-2a7b-409b-a7bd-539d04cbe38a	c3333333-3333-3333-3333-333333333302	30	114	BNI	001000902766	Den Raphaely	11220.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-114	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
84f96f62-10ef-4243-8920-4305fb5a0625	c3333333-3333-3333-3333-333333333302	32	115	BRI	001000910685	Alexander Khoo	3162.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-115	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
0666233e-d45f-4cb0-a645-aae8e38d02c8	c3333333-3333-3333-3333-333333333302	34	116	BCA	001000918604	Shelli Baida	2958.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-116	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
abc8715d-e630-48c7-b4d8-9c5600ffba53	c3333333-3333-3333-3333-333333333302	36	117	MANDIRI	001000926523	Sigal Tobias	2856.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-117	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
e1d28a1d-7ca9-4555-9d74-a0527573aab8	c3333333-3333-3333-3333-333333333302	38	118	BNI	001000934442	Guy Himuro	2652.00	SUCCESS	RC_00	Transfer berhasil	BANKTRXPR-2026-07-118	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
dfa7730a-2b8a-432c-8243-116b69889215	c3333333-3333-3333-3333-333333333302	40	119	BRI	001000942361	Karen Colmenares	2550.00	FAILED	RC_INACTIVE_ACCOUNT	Rekening tujuan tidak aktif	\N	2026-07-25 11:15:00	2026-12-29 08:09:52.517717	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: countries; Type: TABLE DATA; Schema: hr; Owner: admin
--

COPY hr.countries (country_id, country_name, region_id) FROM stdin;
AR	Argentina	2
AU	Australia	3
BE	Belgium	1
BR	Brazil	2
CA	Canada	2
CH	Switzerland	1
CN	China	3
DE	Germany	1
DK	Denmark	1
EG	Egypt	4
FR	France	1
HK	HongKong	3
IL	Israel	4
IN	India	3
IT	Italy	1
JP	Japan	3
KW	Kuwait	4
MX	Mexico	2
NG	Nigeria	4
NL	Netherlands	1
SG	Singapore	3
UK	United Kingdom	1
US	United States of America	2
ZM	Zambia	4
ZW	Zimbabwe	4
\.


--
-- Data for Name: departments; Type: TABLE DATA; Schema: hr; Owner: admin
--

COPY hr.departments (department_id, department_name, location_id) FROM stdin;
1	Administration	1700
2	Marketing	1800
3	Purchasing	1700
4	Human Resources	2400
5	Shipping	1500
6	IT	1400
7	Public Relations	2700
8	Sales	2500
9	Executive	1700
10	Finance	1700
11	Accounting	1700
13	Supply Chain Management	1700
17	DevOps	1700
15	Tes2	1700
\.


--
-- Data for Name: dependents; Type: TABLE DATA; Schema: hr; Owner: admin
--

COPY hr.dependents (dependent_id, first_name, last_name, relationship, employee_id) FROM stdin;
1	Penelope	Gietz	Child	206
2	Nick	Higgins	Child	205
3	Ed	Whalen	Child	200
4	Jennifer	King	Child	100
5	Johnny	Kochhar	Child	101
6	Bette	De Haan	Child	102
7	Grace	Faviet	Child	109
8	Matthew	Chen	Child	110
9	Joe	Sciarra	Child	111
10	Christian	Urman	Child	112
11	Zero	Popp	Child	113
12	Karl	Greenberg	Child	108
13	Uma	Mavris	Child	203
14	Vivien	Hunold	Child	103
15	Cuba	Ernst	Child	104
16	Fred	Austin	Child	105
17	Helen	Pataballa	Child	106
18	Dan	Lorentz	Child	107
19	Bob	Hartstein	Child	201
20	Lucille	Fay	Child	202
21	Kirsten	Baer	Child	204
22	Elvis	Khoo	Child	115
23	Sandra	Baida	Child	116
24	Cameron	Tobias	Child	117
25	Kevin	Himuro	Child	118
26	Rip	Colmenares	Child	119
27	Julia	Raphaely	Child	114
28	Woody	Russell	Child	145
29	Alec	Partners	Child	146
30	Sandra	Taylor	Child	176
\.


--
-- Data for Name: employee_bank_accounts; Type: TABLE DATA; Schema: hr; Owner: admin
--

COPY hr.employee_bank_accounts (bank_account_id, employee_id, bank_name, bank_code, account_number, account_holder_name, is_primary, is_verified, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: employee_photos; Type: TABLE DATA; Schema: hr; Owner: admin
--

COPY hr.employee_photos (photo_id, employee_id, storage_key, mime_type, file_size, is_current, uploaded_by, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: employees; Type: TABLE DATA; Schema: hr; Owner: admin
--

COPY hr.employees (employee_id, first_name, last_name, email, phone_number, hire_date, job_id, salary, manager_id, department_id, employment_status, employment_type, termination_date, created_at, updated_at, user_id) FROM stdin;
100	Steven	King	steven.king@acme.us	515.123.4567	1987-06-17	4	24000.00	\N	9	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
101	Neena	Kochhar	neena.kochhar@acme.us	515.123.4568	1989-09-21	5	17000.00	100	9	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
102	Lex	De Haan	lex.de haan@acme.us	515.123.4569	1993-01-13	5	17000.00	100	9	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
103	Alexander	Hunold	alexander.hunold@acme.us	590.423.4567	1990-01-03	9	9000.00	102	6	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
104	Bruce	Ernst	bruce.ernst@acme.us	590.423.4568	1991-05-21	9	6000.00	103	6	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
105	David	Austin	david.austin@acme.us	590.423.4569	1997-06-25	9	4800.00	103	6	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
106	Valli	Pataballa	valli.pataballa@acme.us	590.423.4560	1998-02-05	9	4800.00	103	6	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
107	Diana	Lorentz	diana.lorentz@acme.us	590.423.5567	1999-02-07	9	4200.00	103	6	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
108	Nancy	Greenberg	nancy.greenberg@acme.us	515.124.4569	1994-08-17	7	12000.00	101	10	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
109	Daniel	Faviet	daniel.faviet@acme.us	515.124.4169	1994-08-16	6	9000.00	108	10	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
110	John	Chen	john.chen@acme.us	515.124.4269	1997-09-28	6	8200.00	108	10	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
111	Ismael	Sciarra	ismael.sciarra@acme.us	515.124.4369	1997-09-30	6	7700.00	108	10	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
112	Jose Manuel	Urman	jose manuel.urman@acme.us	515.124.4469	1998-03-07	6	7800.00	108	10	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
113	Luis	Popp	luis.popp@acme.us	515.124.4567	1999-12-07	6	6900.00	108	10	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
114	Den	Raphaely	den.raphaely@acme.us	515.127.4561	1994-12-07	14	11000.00	100	3	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
115	Alexander	Khoo	alexander.khoo@acme.us	515.127.4562	1995-05-18	13	3100.00	114	3	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
116	Shelli	Baida	shelli.baida@acme.us	515.127.4563	1997-12-24	13	2900.00	114	3	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
117	Sigal	Tobias	sigal.tobias@acme.us	515.127.4564	1997-07-24	13	2800.00	114	3	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
118	Guy	Himuro	guy.himuro@acme.us	515.127.4565	1998-11-15	13	2600.00	114	3	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
119	Karen	Colmenares	karen.colmenares@acme.us	515.127.4566	1999-08-10	13	2500.00	114	3	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
120	Matthew	Weiss	matthew.weiss@acme.us	650.123.1234	1996-07-18	19	8000.00	100	5	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
121	Adam	Fripp	adam.fripp@acme.us	650.123.2234	1997-04-10	19	8200.00	100	5	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
122	Payam	Kaufling	payam.kaufling@acme.us	650.123.3234	1995-05-01	19	7900.00	100	5	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
123	Shanta	Vollman	shanta.vollman@acme.us	650.123.4234	1997-10-10	19	6500.00	100	5	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
126	Irene	Mikkilineni	irene.mikkilineni@acme.us	650.124.1224	1998-09-28	18	2700.00	120	5	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
145	John	Russell	john.russell@acme.us	\N	1996-10-01	15	14000.00	100	8	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
146	Karen	Partners	karen.partners@acme.us	\N	1997-01-05	15	13500.00	100	8	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
176	Jonathon	Taylor	jonathon.taylor@acme.us	\N	1998-03-24	16	8600.00	100	8	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
177	Jack	Livingston	jack.livingston@acme.us	\N	1998-04-23	16	8400.00	100	8	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
178	Kimberely	Grant	kimberely.grant@acme.us	\N	1999-05-24	16	7000.00	100	8	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
179	Charles	Johnson	charles.johnson@acme.us	\N	2000-01-04	16	6200.00	100	8	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
192	Sarah	Bell	sarah.bell@acme.us	650.501.1876	1996-02-04	17	4000.00	123	5	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
193	Britney	Everett	britney.everett@acme.us	650.501.2876	1997-03-03	17	3900.00	123	5	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
200	Jennifer	Whalen	jennifer.whalen@acme.us	515.123.4444	1987-09-17	3	4400.00	101	1	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
201	Michael	Hartstein	michael.hartstein@acme.us	515.123.5555	1996-02-17	10	13000.00	100	2	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
202	Pat	Fay	pat.fay@acme.us	603.123.6666	1997-08-17	11	6000.00	201	2	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
203	Susan	Mavris	susan.mavris@acme.us	515.123.7777	1994-06-07	8	6500.00	101	4	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
204	Hermann	Baer	hermann.baer@acme.us	515.123.8888	1994-06-07	12	10000.00	101	7	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
205	Shelley	Higgins	shelley.higgins@acme.us	515.123.8080	1994-06-07	2	12000.00	101	11	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
206	William	Gietz	william.gietz@acme.us	515.123.8181	1994-06-07	1	8300.00	205	11	ACTIVE	PERMANENT	\N	2026-12-23 02:26:53.858923	2026-12-23 02:26:53.858923	\N
208	Budi	Santoso	budi.santoso1@example.com	081234567890	2026-12-24	1	750000.00	\N	9	ACTIVE	PERMANENT	\N	2026-12-28 04:21:50.564	2026-12-28 04:21:50.564	\N
209	Budi	Santoso	budi.santoso2@example.com	081234567890	2026-12-24	1	750000.00	100	9	ACTIVE	PERMANENT	\N	2026-12-28 04:23:28.446	2026-12-28 04:23:28.446	\N
207	Budi	Santoso	budi.santoso@example.com	081234567890	2026-12-24	1	750000.00	103	6	ACTIVE	PERMANENT	\N	2026-12-28 03:51:08.764	2026-12-28 04:25:58.819579	\N
\.


--
-- Data for Name: jobs; Type: TABLE DATA; Schema: hr; Owner: admin
--

COPY hr.jobs (job_id, job_title, min_salary, max_salary) FROM stdin;
1	Public Accountant	4200.00	9000.00
2	Accounting Manager	8200.00	16000.00
3	Administration Assistant	3000.00	6000.00
4	President	20000.00	40000.00
5	Administration Vice President	15000.00	30000.00
6	Accountant	4200.00	9000.00
7	Finance Manager	8200.00	16000.00
8	Human Resources Representative	4000.00	9000.00
9	Programmer	4000.00	10000.00
10	Marketing Manager	9000.00	15000.00
11	Marketing Representative	4000.00	9000.00
12	Public Relations Representative	4500.00	10500.00
13	Purchasing Clerk	2500.00	5500.00
14	Purchasing Manager	8000.00	15000.00
15	Sales Manager	10000.00	20000.00
16	Sales Representative	6000.00	12000.00
17	Shipping Clerk	2500.00	5500.00
18	Stock Clerk	2000.00	5000.00
19	Stock Manager	5500.00	8500.00
\.


--
-- Data for Name: locations; Type: TABLE DATA; Schema: hr; Owner: admin
--

COPY hr.locations (location_id, street_address, postal_code, city, state_province, country_id) FROM stdin;
1400	2014 Jabberwocky Rd	26192	Southlake	Texas	US
1500	2011 Interiors Blvd	99236	South San Francisco	California	US
1700	2004 Charade Rd	98199	Seattle	Washington	US
1800	147 Spadina Ave	M5V 2L7	Toronto	Ontario	CA
2400	8204 Arthur St	\N	London	\N	UK
2500	Magdalen Centre, The Oxford Science Park	OX9 9ZB	Oxford	Oxford	UK
2700	Schwanthalerstr. 7031	80925	Munich	Bavaria	DE
\.


--
-- Data for Name: regions; Type: TABLE DATA; Schema: hr; Owner: admin
--

COPY hr.regions (region_id, region_name) FROM stdin;
1	Europe
2	Americas
3	Asia
4	Middle East and Africa
\.


--
-- Data for Name: customer_mapping; Type: TABLE DATA; Schema: oe; Owner: admin
--

COPY oe.customer_mapping (customer_id, location_id, country_id) FROM stdin;
13	16	FR
3	17	UK
1	18	US
11	19	SG
10	20	JP
2	21	CA
7	22	US
12	23	AU
8	24	UK
14	25	NL
5	26	ID
15	27	ID
6	28	ID
4	29	DE
9	30	DE
\.


--
-- Data for Name: customers; Type: TABLE DATA; Schema: oe; Owner: admin
--

COPY oe.customers (customer_id, cust_first_name, cust_last_name, phone_number, cust_email, account_mgr_id, credit_limit, date_of_birth, marital_status, gender, income_level, location_id) FROM stdin;
13	Sophie	Martin	+33 1 5550 0113	sophie.martin@code.id	145	2500.00	1992-03-08	married	F	C: 50,000 - 69,999	16
3	Dolores	Bates	+44 20 5550 0103	dolores.bates@code.id	176	4000.00	1988-11-23	married	F	F: 110,000 - 129,999	17
1	Constantin	Welles	+1 415 555 0101	constantin.welles@code.id	145	5000.00	1985-03-14	married	M	E: 90,000 - 109,999	18
11	Mei	Lim	+65 5550 0111	mei.lim@code.id	178	5500.00	1991-04-27	single	F	F: 110,000 - 129,999	19
10	Akira	Tanaka	+81 3 5550 0110	akira.tanaka@code.id	146	4500.00	1987-08-19	married	M	E: 90,000 - 109,999	20
2	Harrison	Pacino	+1 416 555 0102	harrison.pacino@code.id	146	3500.00	1990-07-02	single	M	D: 70,000 - 89,999	21
7	Emily	Nguyen	+1 206 555 0107	emily.nguyen@code.id	145	2000.00	1996-12-04	single	F	B: 30,000 - 49,999	22
12	Jack	Morrison	+61 2 5550 0112	jack.morrison@code.id	179	3000.00	1984-10-05	divorced	M	D: 70,000 - 89,999	23
8	Oliver	Brandt	+44 20 5550 0108	oliver.brandt@code.id	176	7500.00	1975-06-21	married	M	H: 150,000 - 169,999	24
14	Daan	de Vries	+31 20 555 0114	daan.devries@code.id	177	2000.00	1995-07-15	single	M	B: 30,000 - 49,999	25
5	Sari	Wulandari	+62 22 5550 0105	sari.wulandari@code.id	178	3000.00	1993-05-09	single	F	C: 50,000 - 69,999	26
15	Putri	Ayu	+62 22 5550 0115	putri.ayu@code.id	178	1800.00	1998-01-25	single	F	A: Below 30,000	27
6	Budi	Santoso	+62 21 5550 0106	budi.santoso@code.id	179	6000.00	1982-09-17	married	M	G: 130,000 - 149,999	28
4	Matthias	Keller	+49 89 5550 0104	matthias.keller@code.id	177	2500.00	1979-01-30	divorced	M	C: 50,000 - 69,999	29
9	Lena	Fischer	+49 89 5550 0109	lena.fischer@code.id	177	1500.00	1999-02-11	single	F	A: Below 30,000	30
\.


--
-- Data for Name: inventories; Type: TABLE DATA; Schema: oe; Owner: admin
--

COPY oe.inventories (product_id, warehouse_id, quantity_on_hand) FROM stdin;
1	1	100
3	1	174
4	1	31
6	1	105
7	1	142
9	1	36
10	1	73
12	1	147
13	1	184
15	1	78
16	1	11
2	2	10
3	2	47
5	2	121
6	2	158
8	2	52
9	2	89
11	2	163
12	2	20
14	2	94
15	2	131
17	2	25
1	3	26
2	3	63
4	3	137
5	3	174
7	3	68
8	3	105
10	3	179
11	3	36
13	3	110
14	3	147
16	3	2
17	3	78
1	4	79
3	4	153
4	4	10
6	4	84
7	4	121
9	4	15
10	4	52
12	4	126
13	4	163
15	4	57
16	4	5
2	5	169
3	5	26
5	5	100
6	5	137
8	5	31
9	5	68
11	5	142
12	5	179
14	5	73
15	5	110
17	5	184
1	6	185
2	6	42
4	6	116
5	6	153
7	6	47
8	6	84
10	6	158
11	6	15
13	6	89
14	6	126
16	6	11
17	6	57
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: oe; Owner: admin
--

COPY oe.order_items (order_id, line_item_id, product_id, unit_price, quantity) FROM stdin;
1	1	1	1249.00	1
1	2	5	85.00	1
1	3	6	37.00	2
2	1	10	879.00	1
2	2	12	189.00	1
3	1	3	429.00	2
3	2	7	119.00	2
4	1	8	109.00	3
5	1	2	679.00	5
5	2	6	35.00	5
5	3	4	169.00	5
6	1	11	319.00	1
7	1	14	239.00	2
7	2	9	99.00	2
8	1	13	75.00	2
8	2	12	199.00	1
9	1	1	1299.00	2
10	1	17	139.00	1
10	2	15	55.00	1
11	1	3	449.00	1
11	2	5	89.00	1
11	3	7	125.00	1
12	1	10	899.00	1
13	1	2	699.00	1
13	2	8	115.00	1
14	1	4	175.00	2
15	1	11	329.00	3
15	2	12	195.00	3
16	1	6	39.00	1
16	2	15	59.00	1
17	1	14	249.00	1
17	2	13	79.00	2
18	1	9	105.00	2
19	1	1	1299.00	1
19	2	3	445.00	1
19	3	7	129.00	1
20	1	12	199.00	2
20	2	8	119.00	1
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: oe; Owner: admin
--

COPY oe.orders (order_id, order_date, order_mode, customer_id, order_status, order_total, sales_rep_id, promotion_id) FROM stdin;
1	2026-01-05 02:15:00+00	direct	1	10	1408.00	145	\N
2	2026-01-12 07:30:00+00	online	2	10	1068.00	\N	\N
3	2026-01-20 04:05:00+00	direct	3	10	1096.00	146	1
4	2026-02-02 09:45:00+00	online	4	10	327.00	\N	2
5	2026-02-14 03:20:00+00	direct	5	10	4415.00	176	\N
6	2026-02-28 06:00:00+00	online	6	9	319.00	\N	\N
7	2026-03-09 01:55:00+00	direct	7	10	676.00	177	\N
8	2026-03-18 12:40:00+00	online	8	10	349.00	\N	1
9	2026-04-03 03:10:00+00	direct	9	8	2598.00	178	\N
10	2026-04-22 05:25:00+00	online	10	10	194.00	\N	\N
11	2026-05-06 08:35:00+00	direct	1	10	663.00	145	2
12	2026-05-19 02:50:00+00	online	11	9	899.00	\N	\N
13	2026-06-02 10:15:00+00	direct	12	7	814.00	179	\N
14	2026-06-25 04:45:00+00	online	13	6	350.00	\N	1
15	2026-07-14 07:05:00+00	direct	14	5	1572.00	146	\N
16	2026-08-08 03:30:00+00	online	15	4	98.00	\N	\N
17	2026-09-01 06:20:00+00	direct	3	3	407.00	176	2
18	2026-10-10 02:00:00+00	online	2	2	210.00	\N	\N
19	2026-11-05 09:10:00+00	direct	5	1	1873.00	177	\N
20	2026-11-28 13:30:00+00	online	8	0	517.00	\N	1
\.


--
-- Data for Name: product_descriptions; Type: TABLE DATA; Schema: oe; Owner: admin
--

COPY oe.product_descriptions (product_id, language_id, translated_name, translated_description) FROM stdin;
1	en	Laptop Pro 14	14-inch laptop, 16 GB RAM, 512 GB SSD, IPS display.
1	id	Laptop Pro 14	Laptop 14 inci, RAM 16 GB, SSD 512 GB, layar IPS.
1	de	Laptop Pro 14	14-Zoll-Laptop, 16 GB RAM, 512 GB SSD, IPS-Display.
2	en	Laptop Basic 15	15-inch laptop for office and school use.
2	id	Laptop Basic 15	Laptop 15 inci untuk kebutuhan kantor dan sekolah.
2	de	Laptop Basic 15	15-Zoll-Laptop fuer Buero und Schule.
3	en	Monitor 27 4K	27-inch 4K monitor with USB-C port.
3	id	Monitor 27 4K	Monitor 27 inci resolusi 4K dengan port USB-C.
3	de	Monitor 27 4K	27-Zoll-4K-Monitor mit USB-C-Anschluss.
4	en	Monitor 24 FHD	24-inch Full HD monitor, IPS panel.
4	id	Monitor 24 FHD	Monitor 24 inci Full HD, panel IPS.
5	en	Mechanical Keyboard	Mechanical keyboard with tactile switches and backlight.
5	id	Keyboard Mekanik	Keyboard mekanik dengan switch tactile dan backlight.
6	en	Wireless Mouse	Ergonomic wireless mouse, up to 12 months battery life.
6	id	Mouse Nirkabel	Mouse nirkabel ergonomis, baterai hingga 12 bulan.
7	en	USB-C Dock	USB-C docking station with HDMI, Ethernet and card reader.
7	id	Dok USB-C	Docking station USB-C dengan HDMI, Ethernet, dan card reader.
8	en	External SSD 1TB	1 TB external SSD, read speed up to 1000 MB/s.
8	id	SSD Eksternal 1TB	SSD eksternal 1 TB, kecepatan baca hingga 1000 MB/s.
9	en	External HDD 4TB	4 TB external hard drive, USB 3.0.
9	id	HDD Eksternal 4TB	Hard disk eksternal 4 TB, USB 3.0.
10	en	Smartphone X	6.5-inch OLED smartphone with 50 MP camera.
10	id	Smartphone X	Smartphone layar OLED 6,5 inci, kamera 50 MP.
11	en	Tablet 10	10-inch tablet with stylus, 128 GB storage.
11	id	Tablet 10	Tablet 10 inci dengan stylus, penyimpanan 128 GB.
12	en	Wireless Headphones	Wireless headphones with active noise cancelling.
12	id	Headphone Nirkabel	Headphone nirkabel dengan noise cancelling aktif.
\.


--
-- Data for Name: product_information; Type: TABLE DATA; Schema: oe; Owner: admin
--

COPY oe.product_information (product_id, product_name, product_description, category_id, weight_class, warranty_period, supplier_id, product_status, list_price, min_price, catalog_url) FROM stdin;
1	Laptop Pro 14	Laptop 14 inci, 16 GB RAM, SSD 512 GB, layar IPS.	11	2	2 years	101	orderable	1299.00	1050.00	www.code.id/p/laptop-pro-14
2	Laptop Basic 15	Laptop 15 inci untuk kebutuhan kantor dan sekolah.	11	3	1 year	101	orderable	699.00	560.00	www.code.id/p/laptop-basic-15
3	Monitor 27 4K	Monitor 27 inci resolusi 4K dengan port USB-C.	12	3	3 years	102	orderable	449.00	360.00	www.code.id/p/monitor-27-4k
4	Monitor 24 FHD	Monitor 24 inci Full HD, panel IPS.	12	2	3 years	102	orderable	179.00	140.00	www.code.id/p/monitor-24-fhd
5	Mechanical Keyboard	Keyboard mekanik dengan switch tactile dan backlight.	12	1	1 year	103	orderable	89.00	65.00	www.code.id/p/mech-keyboard
6	Wireless Mouse	Mouse nirkabel ergonomis, baterai hingga 12 bulan.	12	1	1 year	103	orderable	39.00	28.00	www.code.id/p/wireless-mouse
7	USB-C Dock	Docking station USB-C dengan HDMI, Ethernet, dan card reader.	12	1	2 years	103	orderable	129.00	95.00	www.code.id/p/usbc-dock
8	External SSD 1TB	SSD eksternal 1 TB, kecepatan baca hingga 1000 MB/s.	13	1	3 years	104	orderable	119.00	90.00	www.code.id/p/ssd-1tb
9	External HDD 4TB	Hard disk eksternal 4 TB, USB 3.0.	13	2	2 years	104	orderable	109.00	85.00	www.code.id/p/hdd-4tb
10	Smartphone X	Smartphone layar OLED 6,5 inci, kamera 50 MP.	14	1	1 year	105	orderable	899.00	750.00	www.code.id/p/smartphone-x
11	Tablet 10	Tablet 10 inci dengan stylus, penyimpanan 128 GB.	14	2	1 year	105	orderable	329.00	260.00	www.code.id/p/tablet-10
12	Wireless Headphones	Headphone nirkabel dengan noise cancelling aktif.	15	1	1 year	106	orderable	199.00	150.00	www.code.id/p/headphones
13	Bluetooth Speaker	Speaker Bluetooth portabel tahan air, baterai 12 jam.	15	1	1 year	106	orderable	79.00	55.00	www.code.id/p/bt-speaker
14	Laser Printer	Printer laser monokrom dengan Wi-Fi dan duplex otomatis.	16	4	2 years	107	orderable	249.00	195.00	www.code.id/p/laser-printer
15	Webcam HD	Webcam 1080p dengan mikrofon ganda.	12	1	1 year	103	orderable	59.00	42.00	www.code.id/p/webcam-hd
16	Wi-Fi 5 Router	Router dual-band Wi-Fi 5 (model lama).	17	2	1 year	108	obsolete	69.00	45.00	www.code.id/p/router-wifi5
17	Wi-Fi 6 Router	Router dual-band Wi-Fi 6 dengan 4 port Gigabit.	17	2	2 years	108	orderable	149.00	110.00	www.code.id/p/router-wifi6
18	Smartwatch Z	Smartwatch dengan sensor kesehatan (belum dirilis).	14	1	1 year	105	planned	249.00	200.00	www.code.id/p/smartwatch-z
\.


--
-- Data for Name: warehouses; Type: TABLE DATA; Schema: oe; Owner: admin
--

COPY oe.warehouses (warehouse_id, warehouse_name, location_id, warehouse_spec) FROM stdin;
1	Southlake, Texas	1400	<Warehouse whNo="1"><Building>Owned</Building><Area>25000</Area><Docks>2</Docks><DockType>Rear load</DockType><WaterAccess>false</WaterAccess><RailAccess>N</RailAccess><Parking>Street</Parking></Warehouse>
2	San Francisco	1500	<Warehouse whNo="2"><Building>Rented</Building><Area>50000</Area><Docks>1</Docks><DockType>Side load</DockType><WaterAccess>true</WaterAccess><RailAccess>N</RailAccess><Parking>Lot</Parking></Warehouse>
3	Seattle, Washington	1700	<Warehouse whNo="3"><Building>Rented</Building><Area>35700</Area><Docks>1</Docks><DockType>Rear load</DockType><WaterAccess>false</WaterAccess><RailAccess>N</RailAccess><Parking>Lot</Parking></Warehouse>
4	Toronto	1800	<Warehouse whNo="4"><Building>Owned</Building><Area>40000</Area><Docks>3</Docks><DockType>Side load</DockType><WaterAccess>false</WaterAccess><RailAccess>Y</RailAccess><Parking>Lot</Parking></Warehouse>
5	London	2400	<Warehouse whNo="5"><Building>Owned</Building><Area>30000</Area><Docks>2</Docks><DockType>Rear load</DockType><WaterAccess>false</WaterAccess><RailAccess>Y</RailAccess><Parking>Street</Parking></Warehouse>
6	Munich, Germany	2700	<Warehouse whNo="6"><Building>Rented</Building><Area>45000</Area><Docks>2</Docks><DockType>Side load</DockType><WaterAccess>false</WaterAccess><RailAccess>Y</RailAccess><Parking>Lot</Parking></Warehouse>
\.


--
-- Data for Name: countries; Type: TABLE DATA; Schema: quiz; Owner: admin
--

COPY quiz.countries (country_id, country_name, region_id) FROM stdin;
\.


--
-- Data for Name: departments; Type: TABLE DATA; Schema: quiz; Owner: admin
--

COPY quiz.departments (department_id, department_name, location_id) FROM stdin;
\.


--
-- Data for Name: dependents; Type: TABLE DATA; Schema: quiz; Owner: admin
--

COPY quiz.dependents (dependent_id, first_name, last_name, relationship, employee_id) FROM stdin;
\.


--
-- Data for Name: employee_bank_accounts; Type: TABLE DATA; Schema: quiz; Owner: admin
--

COPY quiz.employee_bank_accounts (bank_account_id, employee_id, bank_name, bank_code, account_number, account_holder_name, is_primary, is_verified, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: employees; Type: TABLE DATA; Schema: quiz; Owner: admin
--

COPY quiz.employees (employee_id, first_name, last_name, email, phone_number, hire_date, job_id, salary, manager_id, department_id, employment_status, employment_type, termination_date, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: jobs; Type: TABLE DATA; Schema: quiz; Owner: admin
--

COPY quiz.jobs (job_id, job_title, min_salary, max_salary) FROM stdin;
\.


--
-- Data for Name: locations; Type: TABLE DATA; Schema: quiz; Owner: admin
--

COPY quiz.locations (location_id, street_address, postal_code, city, state_province, country_id) FROM stdin;
\.


--
-- Data for Name: regions; Type: TABLE DATA; Schema: quiz; Owner: admin
--

COPY quiz.regions (region_id, region_name) FROM stdin;
\.


--
-- Data for Name: kafka_outbox_events; Type: TABLE DATA; Schema: saga; Owner: admin
--

COPY saga.kafka_outbox_events (event_id, saga_id, task_id, aggregate_type, event_type, payload, status, created_at, processed_at) FROM stdin;
b5a91536-e942-409c-bfeb-1cffadd02791	a1111111-1111-1111-1111-111111111101	be505e78-077a-4810-84f9-92133a479079	PAYROLL	payroll.approved.finance	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Approval from Director Finance"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 15:30:00
8bf8044a-3545-41d9-9570-20c379cf591b	a1111111-1111-1111-1111-111111111102	5739e4db-d2a4-4e81-b9aa-7d1fb275d2c1	PAYROLL	payroll.approved.finance	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Approval from Director Finance"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 15:30:00
ea04c1a0-3d19-4561-98a1-d5037cf142d7	a1111111-1111-1111-1111-111111111101	e3213da1-4ebc-4070-bcb1-a1995dcac4b3	PAYROLL	payroll.approved.utama	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Approval from Director Utama"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 16:30:00
5b4a57ac-ecfc-4532-ad5a-f6c36e0c1033	a1111111-1111-1111-1111-111111111102	fc5a41d5-b9d9-4902-8a58-b06290f22519	PAYROLL	payroll.approved.utama	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Approval from Director Utama"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 16:30:00
edba15ba-6a43-4e5e-af9c-94d4fc2fca4c	a1111111-1111-1111-1111-111111111101	77a7fbcb-827e-4f3c-8d21-c733e34a1219	PAYROLL	payroll.attendance.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Calculate Absensi"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 10:30:00
2a4a27bb-42db-43a9-9579-108f0bed6b76	a1111111-1111-1111-1111-111111111102	1be86238-7329-4793-9036-fce46fa2d25b	PAYROLL	payroll.attendance.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Calculate Absensi"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 10:30:00
bbe51da8-f1f6-4b58-8af0-d76141d6f3e4	a1111111-1111-1111-1111-111111111103	8ab311ad-d346-4e50-bc37-e987841a4bf1	PAYROLL	payroll.attendance.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111103", "task_name": "Calculate Absensi"}	PROCESSED	2026-12-29 08:09:52.517717	2026-08-25 10:30:00
59f019e5-6df0-4396-8d1a-b7b872e8ac77	a1111111-1111-1111-1111-111111111101	68fc3adb-4f60-4178-902e-da0d85e092e0	PAYROLL	payroll.biztrip.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Calculate Business Trip"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 11:30:00
f9160616-d065-4a34-9e68-50921b59dc29	a1111111-1111-1111-1111-111111111102	27389900-6d5b-4a59-a1c5-93d56324e0b6	PAYROLL	payroll.biztrip.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Calculate Business Trip"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 11:30:00
6ea9a9ad-413d-4855-8964-377330e0de85	a1111111-1111-1111-1111-111111111103	546de78b-4ba1-41d6-80e0-19a9792b2ea5	PAYROLL	payroll.biztrip.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111103", "task_name": "Calculate Business Trip"}	PROCESSED	2026-12-29 08:09:52.517717	2026-08-25 11:30:00
f43419ae-c55f-4ebd-aa9c-5bb862b5a1e8	a1111111-1111-1111-1111-111111111101	fa9ac879-a705-4861-9bcb-395f00746d31	PAYROLL	payroll.healthinsurance.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Calculate Health Insurance"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 13:30:00
5850a99a-0bcb-481e-862c-9d524892c7fe	a1111111-1111-1111-1111-111111111102	8023eb7d-729c-49c3-a84e-cdfd9a73fb10	PAYROLL	payroll.healthinsurance.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Calculate Health Insurance"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 13:30:00
a9af6ad5-f8c4-44df-8809-7476574e4aca	a1111111-1111-1111-1111-111111111101	096bee6d-8ec6-44ac-9610-876e5473d924	PAYROLL	payroll.overtime.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Calculate Overtime"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 12:30:00
2154e60e-901f-475d-9563-34140c16e089	a1111111-1111-1111-1111-111111111102	1800fda6-92a9-40ad-b833-b44fa4cff085	PAYROLL	payroll.overtime.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Calculate Overtime"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 12:30:00
436d8ad7-da4a-41eb-9a80-3b8f3810928e	a1111111-1111-1111-1111-111111111103	26ac7c99-908f-4f49-a0e9-ee125fc780db	PAYROLL	payroll.overtime.calculated	{"saga_id": "a1111111-1111-1111-1111-111111111103", "task_name": "Calculate Overtime"}	PROCESSED	2026-12-29 08:09:52.517717	2026-08-25 12:30:00
c5c08c20-9149-408b-bb6e-02d4584452ec	a1111111-1111-1111-1111-111111111101	c7b81b71-a69e-4976-b121-e70832e93ab9	PAYROLL	payroll.transfer.callback_received	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Callback From Bank"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 18:30:00
4dde6429-15c5-4d3f-80b6-a4310fd8740d	a1111111-1111-1111-1111-111111111102	41d6e951-49ee-4b9d-9748-6844d2c9ae44	PAYROLL	payroll.transfer.callback_received	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Callback From Bank"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 18:30:00
5634bc42-3e65-4780-87be-c49e9ee0d723	a1111111-1111-1111-1111-111111111101	a337b02f-e669-43aa-9c77-013efeedff59	PAYROLL	payroll.employee.generated	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Generate Payroll Employee"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 14:30:00
f089267a-b194-47c2-97fa-655c016e7755	a1111111-1111-1111-1111-111111111102	a03b47d1-4726-45b9-8dbb-4950eda660b3	PAYROLL	payroll.employee.generated	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Generate Payroll Employee"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 14:30:00
94ac5017-d677-45e6-b85c-5a985b188b23	a1111111-1111-1111-1111-111111111101	0be01106-aaa8-4c7e-b70e-80ea372c9782	PAYROLL	payroll.transfer.sent	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Kliring To Bank"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 17:30:00
52fabafc-394d-4094-b446-02d726685797	a1111111-1111-1111-1111-111111111102	61cbf40f-6e60-443e-8e50-7c2ad9befc2c	PAYROLL	payroll.transfer.sent	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Kliring To Bank"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 17:30:00
4f388449-2f4e-4471-8180-5866e458ee08	a1111111-1111-1111-1111-111111111101	a540c19c-786e-47a0-a79f-0af6148cb1bc	PAYROLL	payroll.notif.sent	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Send Notif To Employee"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 19:30:00
2962e23f-3c23-462e-a1bc-06b12883a3f7	a1111111-1111-1111-1111-111111111102	73766894-f237-4e80-a832-197b0df77e8e	PAYROLL	payroll.notif.sent	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Send Notif To Employee"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 19:30:00
4141caaf-79d0-4cc4-bed1-e460a5b348ed	a1111111-1111-1111-1111-111111111101	95c0f161-6ea2-4d43-b298-d89746d1eb50	PAYROLL	payroll.run.started	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Run Payroll"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 09:30:00
f8e4cc6d-a421-483e-95e0-e53de5144332	a1111111-1111-1111-1111-111111111102	8787f4de-2578-4fcd-82f9-e157b9c00c73	PAYROLL	payroll.run.started	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Run Payroll"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 09:30:00
8db90901-02dd-4f05-8d4b-d951a14bed37	a1111111-1111-1111-1111-111111111103	3fea6181-066a-4c08-b8ff-a048179dd207	PAYROLL	payroll.run.started	{"saga_id": "a1111111-1111-1111-1111-111111111103", "task_name": "Run Payroll"}	PROCESSED	2026-12-29 08:09:52.517717	2026-08-25 09:30:00
4e4c70a1-e411-4fba-b50c-a82133b8eb8f	a1111111-1111-1111-1111-111111111101	4a9736fe-3b46-4ab6-9e7e-ac52ac054f86	PAYROLL	payroll.run.closed	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "System Closed"}	PROCESSED	2026-12-29 08:09:52.517717	2026-06-25 20:30:00
f3a892f8-5f1e-4321-89fa-5e5138217776	a1111111-1111-1111-1111-111111111102	48908479-e59d-474a-b7c6-ca5cdd9231c8	PAYROLL	payroll.run.closed	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "System Closed"}	PROCESSED	2026-12-29 08:09:52.517717	2026-07-25 20:30:00
\.


--
-- Data for Name: saga_instances; Type: TABLE DATA; Schema: saga; Owner: admin
--

COPY saga.saga_instances (saga_id, domain_context, reference_id, status, current_step_code, created_at, updated_at) FROM stdin;
a1111111-1111-1111-1111-111111111101	PAYROLL	PAYROLL-2026-06	COMPLETED	SYSTEM_CLOSED	2026-06-25 08:00:00	2026-06-25 10:00:00
a1111111-1111-1111-1111-111111111102	PAYROLL	PAYROLL-2026-07	COMPLETED	SYSTEM_CLOSED	2026-07-25 08:00:00	2026-07-25 11:30:00
a1111111-1111-1111-1111-111111111103	PAYROLL	PAYROLL-2026-08	IN_PROGRESS	CALC_HEALTH_INS	2026-08-25 08:00:00	2026-08-25 08:45:00
\.


--
-- Data for Name: saga_task_attempts; Type: TABLE DATA; Schema: saga; Owner: admin
--

COPY saga.saga_task_attempts (attempt_id, task_id, attempt_no, status, request_payload, response_payload, http_status, error_message, started_at, finished_at, created_at) FROM stdin;
6aafbe3e-e5d2-49e4-a014-b9bcb235ae7b	c7b81b71-a69e-4976-b121-e70832e93ab9	1	SUCCESS	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Callback From Bank"}	{"result": "ok"}	200	\N	2026-06-25 18:00:00	2026-06-25 18:30:00	2026-12-29 08:09:52.517717
7da8f3ed-597f-46e8-aa65-a53272c84266	41d6e951-49ee-4b9d-9748-6844d2c9ae44	1	SUCCESS	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Callback From Bank"}	{"result": "ok"}	200	\N	2026-07-25 18:00:00	2026-07-25 18:30:00	2026-12-29 08:09:52.517717
07d06149-c7c5-4a6b-89cd-326ae67bdff9	0be01106-aaa8-4c7e-b70e-80ea372c9782	1	SUCCESS	{"saga_id": "a1111111-1111-1111-1111-111111111101", "task_name": "Kliring To Bank"}	{"result": "ok"}	200	\N	2026-06-25 17:00:00	2026-06-25 17:30:00	2026-12-29 08:09:52.517717
7e63b2d6-cc5e-4d43-93f8-95605f62c50e	61cbf40f-6e60-443e-8e50-7c2ad9befc2c	1	SUCCESS	{"saga_id": "a1111111-1111-1111-1111-111111111102", "task_name": "Kliring To Bank"}	{"result": "ok"}	200	\N	2026-07-25 17:00:00	2026-07-25 17:30:00	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: saga_tasks; Type: TABLE DATA; Schema: saga; Owner: admin
--

COPY saga.saga_tasks (task_id, saga_id, task_name, status, assigned_to_emp_id, started_at, completed_at, due_date, input_payload, output_payload, error_message, retry_count, last_attempt_at, created_at) FROM stdin;
be505e78-077a-4810-84f9-92133a479079	a1111111-1111-1111-1111-111111111101	Approval from Director Finance	COMPLETED	100	2026-06-25 15:00:00	2026-06-25 15:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
5739e4db-d2a4-4e81-b9aa-7d1fb275d2c1	a1111111-1111-1111-1111-111111111102	Approval from Director Finance	COMPLETED	100	2026-07-25 15:00:00	2026-07-25 15:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
a36414f5-4831-4894-a84d-6eccf5105ca3	a1111111-1111-1111-1111-111111111103	Approval from Director Finance	PENDING	100	\N	\N	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
e3213da1-4ebc-4070-bcb1-a1995dcac4b3	a1111111-1111-1111-1111-111111111101	Approval from Director Utama	COMPLETED	100	2026-06-25 16:00:00	2026-06-25 16:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
fc5a41d5-b9d9-4902-8a58-b06290f22519	a1111111-1111-1111-1111-111111111102	Approval from Director Utama	COMPLETED	100	2026-07-25 16:00:00	2026-07-25 16:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
e482c95c-f26c-453a-8212-c53839d45549	a1111111-1111-1111-1111-111111111103	Approval from Director Utama	PENDING	100	\N	\N	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
77a7fbcb-827e-4f3c-8d21-c733e34a1219	a1111111-1111-1111-1111-111111111101	Calculate Absensi	COMPLETED	\N	2026-06-25 10:00:00	2026-06-25 10:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
1be86238-7329-4793-9036-fce46fa2d25b	a1111111-1111-1111-1111-111111111102	Calculate Absensi	COMPLETED	\N	2026-07-25 10:00:00	2026-07-25 10:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
8ab311ad-d346-4e50-bc37-e987841a4bf1	a1111111-1111-1111-1111-111111111103	Calculate Absensi	COMPLETED	\N	2026-08-25 10:00:00	2026-08-25 10:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
68fc3adb-4f60-4178-902e-da0d85e092e0	a1111111-1111-1111-1111-111111111101	Calculate Business Trip	COMPLETED	\N	2026-06-25 11:00:00	2026-06-25 11:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
27389900-6d5b-4a59-a1c5-93d56324e0b6	a1111111-1111-1111-1111-111111111102	Calculate Business Trip	COMPLETED	\N	2026-07-25 11:00:00	2026-07-25 11:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
546de78b-4ba1-41d6-80e0-19a9792b2ea5	a1111111-1111-1111-1111-111111111103	Calculate Business Trip	COMPLETED	\N	2026-08-25 11:00:00	2026-08-25 11:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
fa9ac879-a705-4861-9bcb-395f00746d31	a1111111-1111-1111-1111-111111111101	Calculate Health Insurance	COMPLETED	\N	2026-06-25 13:00:00	2026-06-25 13:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
8023eb7d-729c-49c3-a84e-cdfd9a73fb10	a1111111-1111-1111-1111-111111111102	Calculate Health Insurance	COMPLETED	\N	2026-07-25 13:00:00	2026-07-25 13:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
b99b4601-6349-41b1-8659-cfede7e85446	a1111111-1111-1111-1111-111111111103	Calculate Health Insurance	IN_PROGRESS	\N	2026-08-25 13:00:00	\N	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
096bee6d-8ec6-44ac-9610-876e5473d924	a1111111-1111-1111-1111-111111111101	Calculate Overtime	COMPLETED	\N	2026-06-25 12:00:00	2026-06-25 12:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
1800fda6-92a9-40ad-b833-b44fa4cff085	a1111111-1111-1111-1111-111111111102	Calculate Overtime	COMPLETED	\N	2026-07-25 12:00:00	2026-07-25 12:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
26ac7c99-908f-4f49-a0e9-ee125fc780db	a1111111-1111-1111-1111-111111111103	Calculate Overtime	COMPLETED	\N	2026-08-25 12:00:00	2026-08-25 12:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
c7b81b71-a69e-4976-b121-e70832e93ab9	a1111111-1111-1111-1111-111111111101	Callback From Bank	COMPLETED	\N	2026-06-25 18:00:00	2026-06-25 18:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
41d6e951-49ee-4b9d-9748-6844d2c9ae44	a1111111-1111-1111-1111-111111111102	Callback From Bank	COMPLETED	\N	2026-07-25 18:00:00	2026-07-25 18:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
43e4044d-93ed-4185-8ea1-f033f20e35a4	a1111111-1111-1111-1111-111111111103	Callback From Bank	PENDING	\N	\N	\N	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
a337b02f-e669-43aa-9c77-013efeedff59	a1111111-1111-1111-1111-111111111101	Generate Payroll Employee	COMPLETED	\N	2026-06-25 14:00:00	2026-06-25 14:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
a03b47d1-4726-45b9-8dbb-4950eda660b3	a1111111-1111-1111-1111-111111111102	Generate Payroll Employee	COMPLETED	\N	2026-07-25 14:00:00	2026-07-25 14:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
ad9c521a-8da1-46e6-8d09-795fed0db918	a1111111-1111-1111-1111-111111111103	Generate Payroll Employee	PENDING	\N	\N	\N	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
0be01106-aaa8-4c7e-b70e-80ea372c9782	a1111111-1111-1111-1111-111111111101	Kliring To Bank	COMPLETED	\N	2026-06-25 17:00:00	2026-06-25 17:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
61cbf40f-6e60-443e-8e50-7c2ad9befc2c	a1111111-1111-1111-1111-111111111102	Kliring To Bank	COMPLETED	\N	2026-07-25 17:00:00	2026-07-25 17:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
50484688-7181-4f0f-889b-b76971f0a856	a1111111-1111-1111-1111-111111111103	Kliring To Bank	PENDING	\N	\N	\N	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
a540c19c-786e-47a0-a79f-0af6148cb1bc	a1111111-1111-1111-1111-111111111101	Send Notif To Employee	COMPLETED	\N	2026-06-25 19:00:00	2026-06-25 19:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
73766894-f237-4e80-a832-197b0df77e8e	a1111111-1111-1111-1111-111111111102	Send Notif To Employee	COMPLETED	\N	2026-07-25 19:00:00	2026-07-25 19:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
1451ad2a-223e-4d99-a1b6-2fa3c3b21b47	a1111111-1111-1111-1111-111111111103	Send Notif To Employee	PENDING	\N	\N	\N	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
95c0f161-6ea2-4d43-b298-d89746d1eb50	a1111111-1111-1111-1111-111111111101	Run Payroll	COMPLETED	\N	2026-06-25 09:00:00	2026-06-25 09:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
8787f4de-2578-4fcd-82f9-e157b9c00c73	a1111111-1111-1111-1111-111111111102	Run Payroll	COMPLETED	\N	2026-07-25 09:00:00	2026-07-25 09:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
3fea6181-066a-4c08-b8ff-a048179dd207	a1111111-1111-1111-1111-111111111103	Run Payroll	COMPLETED	\N	2026-08-25 09:00:00	2026-08-25 09:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
4a9736fe-3b46-4ab6-9e7e-ac52ac054f86	a1111111-1111-1111-1111-111111111101	System Closed	COMPLETED	\N	2026-06-25 20:00:00	2026-06-25 20:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
48908479-e59d-474a-b7c6-ca5cdd9231c8	a1111111-1111-1111-1111-111111111102	System Closed	COMPLETED	\N	2026-07-25 20:00:00	2026-07-25 20:30:00	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
3dc34e3b-8320-4805-a6f3-ecee3bab6867	a1111111-1111-1111-1111-111111111103	System Closed	PENDING	\N	\N	\N	\N	\N	\N	\N	0	\N	2026-12-29 08:09:52.517717
\.


--
-- Data for Name: task_definitions; Type: TABLE DATA; Schema: saga; Owner: admin
--

COPY saga.task_definitions (task_def_id, domain_context, task_code, task_name, sequence_order, task_type, assigned_role, trigger_event, completion_event, timeout_hours, is_required, can_skip, retry_count, is_active, created_at) FROM stdin;
54bd03cb-43ed-412f-874d-c80b7fdd0bdb	PAYROLL	RUN_PAYROLL	Run Payroll	1	AUTO	SYSTEM	payroll.schedule.triggered	payroll.run.started	2	t	f	3	t	2026-12-29 08:09:52.517717
9c84872c-633d-478b-abed-d12711f8b701	PAYROLL	CALC_ATTENDANCE	Calculate Absensi	2	AUTO	SYSTEM	payroll.run.started	payroll.attendance.calculated	4	t	f	3	t	2026-12-29 08:09:52.517717
6f3178f3-4aea-4067-af9c-41f3efdd7dba	PAYROLL	CALC_BIZTRIP	Calculate Business Trip	3	AUTO	SYSTEM	payroll.attendance.calculated	payroll.biztrip.calculated	4	t	t	3	t	2026-12-29 08:09:52.517717
f578461b-495b-42de-a43a-de11ad017419	PAYROLL	CALC_OVERTIME	Calculate Overtime	4	AUTO	SYSTEM	payroll.biztrip.calculated	payroll.overtime.calculated	4	t	f	3	t	2026-12-29 08:09:52.517717
794e6bd7-3c40-46e1-96d8-21611394537b	PAYROLL	CALC_HEALTH_INS	Calculate Health Insurance	5	AUTO	SYSTEM	payroll.overtime.calculated	payroll.healthinsurance.calculated	4	t	f	3	t	2026-12-29 08:09:52.517717
6b703050-ab18-45e1-9c4e-e4de651e7707	PAYROLL	GEN_PAYROLL_EMP	Generate Payroll Employee	6	AUTO	SYSTEM	payroll.healthinsurance.calculated	payroll.employee.generated	4	t	f	3	t	2026-12-29 08:09:52.517717
346f90e6-03a1-42a6-a5ac-a27583deafd4	PAYROLL	APPROVAL_DIR_FINANCE	Approval from Director Finance	7	MANUAL	DIRECTOR_FINANCE	payroll.employee.generated	payroll.approved.finance	48	t	f	0	t	2026-12-29 08:09:52.517717
24795d6a-5494-4f23-ad89-a37133624f7a	PAYROLL	APPROVAL_DIR_UTAMA	Approval from Director Utama	8	MANUAL	DIRECTOR_UTAMA	payroll.approved.finance	payroll.approved.utama	48	t	f	0	t	2026-12-29 08:09:52.517717
11a51203-352f-40ae-b4bd-3dca278bb1db	PAYROLL	KLIRING_BANK	Kliring To Bank	9	INTEGRATION	FINANCE_STAFF	payroll.approved.utama	payroll.transfer.sent	6	t	f	5	t	2026-12-29 08:09:52.517717
88ab6dc6-7208-4240-956a-6e59335bf828	PAYROLL	CALLBACK_BANK	Callback From Bank	10	INTEGRATION	SYSTEM	payroll.transfer.sent	payroll.transfer.callback_received	24	t	f	5	t	2026-12-29 08:09:52.517717
8327297d-9807-4213-bd7c-3b70c7324ae3	PAYROLL	NOTIF_EMPLOYEE	Send Notif To Employee	11	NOTIF	SYSTEM	payroll.transfer.callback_received	payroll.notif.sent	4	t	f	3	t	2026-12-29 08:09:52.517717
47619c67-3e2e-4903-b121-8e3ed1310576	PAYROLL	SYSTEM_CLOSED	System Closed	12	AUTO	SYSTEM	payroll.notif.sent	payroll.run.closed	2	t	f	0	t	2026-12-29 08:09:52.517717
\.


--
-- Name: attendances_attendance_id_seq; Type: SEQUENCE SET; Schema: fin; Owner: admin
--

SELECT pg_catalog.setval('fin.attendances_attendance_id_seq', 993, true);


--
-- Name: business_trip_trip_id_seq; Type: SEQUENCE SET; Schema: fin; Owner: admin
--

SELECT pg_catalog.setval('fin.business_trip_trip_id_seq', 6, true);


--
-- Name: company_disbursement_accounts_account_id_seq; Type: SEQUENCE SET; Schema: fin; Owner: admin
--

SELECT pg_catalog.setval('fin.company_disbursement_accounts_account_id_seq', 2, true);


--
-- Name: employee_bank_accounts_account_id_seq; Type: SEQUENCE SET; Schema: fin; Owner: admin
--

SELECT pg_catalog.setval('fin.employee_bank_accounts_account_id_seq', 43, true);


--
-- Name: overtime_overtime_id_seq; Type: SEQUENCE SET; Schema: fin; Owner: admin
--

SELECT pg_catalog.setval('fin.overtime_overtime_id_seq', 7, true);


--
-- Name: payroll_details_detail_id_seq; Type: SEQUENCE SET; Schema: fin; Owner: admin
--

SELECT pg_catalog.setval('fin.payroll_details_detail_id_seq', 120, true);


--
-- Name: payroll_history_payroll_id_seq; Type: SEQUENCE SET; Schema: fin; Owner: admin
--

SELECT pg_catalog.setval('fin.payroll_history_payroll_id_seq', 40, true);


--
-- Name: departments_department_id_seq; Type: SEQUENCE SET; Schema: hr; Owner: admin
--

SELECT pg_catalog.setval('hr.departments_department_id_seq', 18, true);


--
-- Name: dependents_dependent_id_seq; Type: SEQUENCE SET; Schema: hr; Owner: admin
--

SELECT pg_catalog.setval('hr.dependents_dependent_id_seq', 1, false);


--
-- Name: employee_bank_accounts_bank_account_id_seq; Type: SEQUENCE SET; Schema: hr; Owner: admin
--

SELECT pg_catalog.setval('hr.employee_bank_accounts_bank_account_id_seq', 1, false);


--
-- Name: employees_employee_id_seq; Type: SEQUENCE SET; Schema: hr; Owner: admin
--

SELECT pg_catalog.setval('hr.employees_employee_id_seq', 209, true);


--
-- Name: jobs_job_id_seq; Type: SEQUENCE SET; Schema: hr; Owner: admin
--

SELECT pg_catalog.setval('hr.jobs_job_id_seq', 1, false);


--
-- Name: locations_location_id_seq; Type: SEQUENCE SET; Schema: hr; Owner: admin
--

SELECT pg_catalog.setval('hr.locations_location_id_seq', 1, false);


--
-- Name: regions_region_id_seq; Type: SEQUENCE SET; Schema: hr; Owner: admin
--

SELECT pg_catalog.setval('hr.regions_region_id_seq', 5, true);


--
-- Name: customers_customer_id_seq; Type: SEQUENCE SET; Schema: oe; Owner: admin
--

SELECT pg_catalog.setval('oe.customers_customer_id_seq', 15, true);


--
-- Name: orders_order_id_seq; Type: SEQUENCE SET; Schema: oe; Owner: admin
--

SELECT pg_catalog.setval('oe.orders_order_id_seq', 20, true);


--
-- Name: product_information_product_id_seq; Type: SEQUENCE SET; Schema: oe; Owner: admin
--

SELECT pg_catalog.setval('oe.product_information_product_id_seq', 18, true);


--
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE SET; Schema: oe; Owner: admin
--

SELECT pg_catalog.setval('oe.warehouses_warehouse_id_seq', 6, true);


--
-- Name: departments_department_id_seq; Type: SEQUENCE SET; Schema: quiz; Owner: admin
--

SELECT pg_catalog.setval('quiz.departments_department_id_seq', 1, false);


--
-- Name: dependents_dependent_id_seq; Type: SEQUENCE SET; Schema: quiz; Owner: admin
--

SELECT pg_catalog.setval('quiz.dependents_dependent_id_seq', 1, false);


--
-- Name: employee_bank_accounts_bank_account_id_seq; Type: SEQUENCE SET; Schema: quiz; Owner: admin
--

SELECT pg_catalog.setval('quiz.employee_bank_accounts_bank_account_id_seq', 1, false);


--
-- Name: employees_employee_id_seq; Type: SEQUENCE SET; Schema: quiz; Owner: admin
--

SELECT pg_catalog.setval('quiz.employees_employee_id_seq', 1, false);


--
-- Name: jobs_job_id_seq; Type: SEQUENCE SET; Schema: quiz; Owner: admin
--

SELECT pg_catalog.setval('quiz.jobs_job_id_seq', 1, false);


--
-- Name: locations_location_id_seq; Type: SEQUENCE SET; Schema: quiz; Owner: admin
--

SELECT pg_catalog.setval('quiz.locations_location_id_seq', 1, false);


--
-- Name: regions_region_id_seq; Type: SEQUENCE SET; Schema: quiz; Owner: admin
--

SELECT pg_catalog.setval('quiz.regions_region_id_seq', 1, false);


--
-- Name: audit_logs pk_audit_logs; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.audit_logs
    ADD CONSTRAINT pk_audit_logs PRIMARY KEY (log_id);


--
-- Name: oauth_clients pk_oauth_clients; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.oauth_clients
    ADD CONSTRAINT pk_oauth_clients PRIMARY KEY (client_id);


--
-- Name: oauth_providers pk_oauth_providers; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.oauth_providers
    ADD CONSTRAINT pk_oauth_providers PRIMARY KEY (provider_id);


--
-- Name: oauth_states pk_oauth_states; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.oauth_states
    ADD CONSTRAINT pk_oauth_states PRIMARY KEY (state_id);


--
-- Name: otp_codes pk_otp_codes; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.otp_codes
    ADD CONSTRAINT pk_otp_codes PRIMARY KEY (otp_id);


--
-- Name: permissions pk_permissions; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.permissions
    ADD CONSTRAINT pk_permissions PRIMARY KEY (permission_id);


--
-- Name: role_permissions pk_role_permissions; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.role_permissions
    ADD CONSTRAINT pk_role_permissions PRIMARY KEY (role_id, permission_id);


--
-- Name: roles pk_roles; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.roles
    ADD CONSTRAINT pk_roles PRIMARY KEY (role_id);


--
-- Name: user_avatars pk_user_avatars; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_avatars
    ADD CONSTRAINT pk_user_avatars PRIMARY KEY (avatar_id);


--
-- Name: user_oauth_accounts pk_user_oauth_accounts; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_oauth_accounts
    ADD CONSTRAINT pk_user_oauth_accounts PRIMARY KEY (oauth_account_id);


--
-- Name: user_roles pk_user_roles; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_roles
    ADD CONSTRAINT pk_user_roles PRIMARY KEY (user_id, role_id);


--
-- Name: user_tokens pk_user_tokens; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_tokens
    ADD CONSTRAINT pk_user_tokens PRIMARY KEY (token_id);


--
-- Name: users pk_users; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.users
    ADD CONSTRAINT pk_users PRIMARY KEY (user_id);


--
-- Name: user_avatars uq_avatar_storage; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_avatars
    ADD CONSTRAINT uq_avatar_storage UNIQUE (storage_key);


--
-- Name: oauth_clients uq_oauth_client_key; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.oauth_clients
    ADD CONSTRAINT uq_oauth_client_key UNIQUE (client_key);


--
-- Name: oauth_providers uq_oauth_provider_code; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.oauth_providers
    ADD CONSTRAINT uq_oauth_provider_code UNIQUE (provider_code);


--
-- Name: user_oauth_accounts uq_oauth_provider_user; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_oauth_accounts
    ADD CONSTRAINT uq_oauth_provider_user UNIQUE (provider_id, provider_user_id);


--
-- Name: oauth_states uq_oauth_state_value; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.oauth_states
    ADD CONSTRAINT uq_oauth_state_value UNIQUE (state_value);


--
-- Name: user_oauth_accounts uq_oauth_user_provider; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_oauth_accounts
    ADD CONSTRAINT uq_oauth_user_provider UNIQUE (user_id, provider_id);


--
-- Name: permissions uq_permissions_code; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.permissions
    ADD CONSTRAINT uq_permissions_code UNIQUE (permission_code);


--
-- Name: roles uq_roles_code; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.roles
    ADD CONSTRAINT uq_roles_code UNIQUE (role_code);


--
-- Name: users uq_users_email; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.users
    ADD CONSTRAINT uq_users_email UNIQUE (email);


--
-- Name: users uq_users_username; Type: CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.users
    ADD CONSTRAINT uq_users_username UNIQUE (username);


--
-- Name: attendances attendances_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.attendances
    ADD CONSTRAINT attendances_pkey PRIMARY KEY (attendance_id);


--
-- Name: bank_api_credentials bank_api_credentials_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.bank_api_credentials
    ADD CONSTRAINT bank_api_credentials_pkey PRIMARY KEY (credential_id);


--
-- Name: business_trip business_trip_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.business_trip
    ADD CONSTRAINT business_trip_pkey PRIMARY KEY (trip_id);


--
-- Name: company_disbursement_accounts company_disbursement_accounts_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.company_disbursement_accounts
    ADD CONSTRAINT company_disbursement_accounts_pkey PRIMARY KEY (account_id);


--
-- Name: employee_bank_accounts employee_bank_accounts_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.employee_bank_accounts
    ADD CONSTRAINT employee_bank_accounts_pkey PRIMARY KEY (account_id);


--
-- Name: inbound_webhook_log inbound_webhook_log_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.inbound_webhook_log
    ADD CONSTRAINT inbound_webhook_log_pkey PRIMARY KEY (webhook_log_id);


--
-- Name: overtime overtime_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.overtime
    ADD CONSTRAINT overtime_pkey PRIMARY KEY (overtime_id);


--
-- Name: payroll_details payroll_details_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_details
    ADD CONSTRAINT payroll_details_pkey PRIMARY KEY (detail_id);


--
-- Name: payroll_history payroll_history_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_history
    ADD CONSTRAINT payroll_history_pkey PRIMARY KEY (payroll_id);


--
-- Name: payroll_transfer_batches payroll_transfer_batches_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_transfer_batches
    ADD CONSTRAINT payroll_transfer_batches_pkey PRIMARY KEY (transfer_batch_id);


--
-- Name: payroll_transfer_details payroll_transfer_details_pkey; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_transfer_details
    ADD CONSTRAINT payroll_transfer_details_pkey PRIMARY KEY (transfer_detail_id);


--
-- Name: payroll_runs pk_payroll_runs; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_runs
    ADD CONSTRAINT pk_payroll_runs PRIMARY KEY (run_id);


--
-- Name: bank_api_credentials uq_bank_provider; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.bank_api_credentials
    ADD CONSTRAINT uq_bank_provider UNIQUE (provider_name);


--
-- Name: attendances uq_emp_date; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.attendances
    ADD CONSTRAINT uq_emp_date UNIQUE (employee_id, attendance_date);


--
-- Name: inbound_webhook_log uq_iwl_external_event; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.inbound_webhook_log
    ADD CONSTRAINT uq_iwl_external_event UNIQUE (external_event_id);


--
-- Name: payroll_history uq_payroll_period; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_history
    ADD CONSTRAINT uq_payroll_period UNIQUE (employee_id, period_month, period_year);


--
-- Name: payroll_runs uq_payroll_run_code; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_runs
    ADD CONSTRAINT uq_payroll_run_code UNIQUE (run_code);


--
-- Name: payroll_runs uq_payroll_run_period; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_runs
    ADD CONSTRAINT uq_payroll_run_period UNIQUE (period_month, period_year, run_type, department_id);


--
-- Name: payroll_transfer_batches uq_ptb_ext_ref; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_transfer_batches
    ADD CONSTRAINT uq_ptb_ext_ref UNIQUE (external_ref_no);


--
-- Name: payroll_transfer_details uq_ptd_batch_payroll; Type: CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_transfer_details
    ADD CONSTRAINT uq_ptd_batch_payroll UNIQUE (transfer_batch_id, payroll_id);


--
-- Name: countries countries_pkey; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.countries
    ADD CONSTRAINT countries_pkey PRIMARY KEY (country_id);


--
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (department_id);


--
-- Name: dependents dependents_pkey; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.dependents
    ADD CONSTRAINT dependents_pkey PRIMARY KEY (dependent_id);


--
-- Name: employee_bank_accounts employee_bank_accounts_pkey; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employee_bank_accounts
    ADD CONSTRAINT employee_bank_accounts_pkey PRIMARY KEY (bank_account_id);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (job_id);


--
-- Name: locations locations_pkey; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.locations
    ADD CONSTRAINT locations_pkey PRIMARY KEY (location_id);


--
-- Name: employee_photos pk_employee_photos; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employee_photos
    ADD CONSTRAINT pk_employee_photos PRIMARY KEY (photo_id);


--
-- Name: regions regions_pkey; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.regions
    ADD CONSTRAINT regions_pkey PRIMARY KEY (region_id);


--
-- Name: employee_photos uq_emp_photo_storage; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employee_photos
    ADD CONSTRAINT uq_emp_photo_storage UNIQUE (storage_key);


--
-- Name: employees uq_employees_email; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employees
    ADD CONSTRAINT uq_employees_email UNIQUE (email);


--
-- Name: employees uq_employees_user; Type: CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employees
    ADD CONSTRAINT uq_employees_user UNIQUE (user_id);


--
-- Name: customer_mapping customer_mapping_pkey; Type: CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.customer_mapping
    ADD CONSTRAINT customer_mapping_pkey PRIMARY KEY (customer_id);


--
-- Name: customers customers_cust_email_key; Type: CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.customers
    ADD CONSTRAINT customers_cust_email_key UNIQUE (cust_email);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);


--
-- Name: inventories inventories_pkey; Type: CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.inventories
    ADD CONSTRAINT inventories_pkey PRIMARY KEY (product_id, warehouse_id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (order_id, line_item_id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (order_id);


--
-- Name: product_descriptions product_descriptions_pkey; Type: CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.product_descriptions
    ADD CONSTRAINT product_descriptions_pkey PRIMARY KEY (product_id, language_id);


--
-- Name: product_information product_information_pkey; Type: CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.product_information
    ADD CONSTRAINT product_information_pkey PRIMARY KEY (product_id);


--
-- Name: warehouses warehouses_pkey; Type: CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.warehouses
    ADD CONSTRAINT warehouses_pkey PRIMARY KEY (warehouse_id);


--
-- Name: countries countries_pkey; Type: CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.countries
    ADD CONSTRAINT countries_pkey PRIMARY KEY (country_id);


--
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (department_id);


--
-- Name: dependents dependents_pkey; Type: CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.dependents
    ADD CONSTRAINT dependents_pkey PRIMARY KEY (dependent_id);


--
-- Name: employee_bank_accounts employee_bank_accounts_pkey; Type: CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.employee_bank_accounts
    ADD CONSTRAINT employee_bank_accounts_pkey PRIMARY KEY (bank_account_id);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (job_id);


--
-- Name: locations locations_pkey; Type: CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.locations
    ADD CONSTRAINT locations_pkey PRIMARY KEY (location_id);


--
-- Name: regions regions_pkey; Type: CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.regions
    ADD CONSTRAINT regions_pkey PRIMARY KEY (region_id);


--
-- Name: employees uq_quiz_employees_email; Type: CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.employees
    ADD CONSTRAINT uq_quiz_employees_email UNIQUE (email);


--
-- Name: kafka_outbox_events kafka_outbox_events_pkey; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.kafka_outbox_events
    ADD CONSTRAINT kafka_outbox_events_pkey PRIMARY KEY (event_id);


--
-- Name: saga_instances saga_instances_pkey; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.saga_instances
    ADD CONSTRAINT saga_instances_pkey PRIMARY KEY (saga_id);


--
-- Name: saga_task_attempts saga_task_attempts_pkey; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.saga_task_attempts
    ADD CONSTRAINT saga_task_attempts_pkey PRIMARY KEY (attempt_id);


--
-- Name: saga_tasks saga_tasks_pkey; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.saga_tasks
    ADD CONSTRAINT saga_tasks_pkey PRIMARY KEY (task_id);


--
-- Name: task_definitions task_definitions_pkey; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.task_definitions
    ADD CONSTRAINT task_definitions_pkey PRIMARY KEY (task_def_id);


--
-- Name: kafka_outbox_events uq_outbox_task_event; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.kafka_outbox_events
    ADD CONSTRAINT uq_outbox_task_event UNIQUE (task_id, event_type);


--
-- Name: saga_instances uq_saga_domain_ref; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.saga_instances
    ADD CONSTRAINT uq_saga_domain_ref UNIQUE (domain_context, reference_id);


--
-- Name: saga_tasks uq_saga_task_name; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.saga_tasks
    ADD CONSTRAINT uq_saga_task_name UNIQUE (saga_id, task_name);


--
-- Name: saga_task_attempts uq_sta_task_attempt; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.saga_task_attempts
    ADD CONSTRAINT uq_sta_task_attempt UNIQUE (task_id, attempt_no);


--
-- Name: task_definitions uq_task_domain_code; Type: CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.task_definitions
    ADD CONSTRAINT uq_task_domain_code UNIQUE (domain_context, task_code);


--
-- Name: idx_al_created; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_al_created ON account.audit_logs USING btree (created_at);


--
-- Name: idx_al_user_action; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_al_user_action ON account.audit_logs USING btree (user_id, action);


--
-- Name: idx_avatar_user; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_avatar_user ON account.user_avatars USING btree (user_id, created_at DESC) WHERE (deleted_at IS NULL);


--
-- Name: idx_oauth_states_expires; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_oauth_states_expires ON account.oauth_states USING btree (expires_at) WHERE (is_used = false);


--
-- Name: idx_oauth_states_user_id; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_oauth_states_user_id ON account.oauth_states USING btree (user_id);


--
-- Name: idx_oauth_states_value; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_oauth_states_value ON account.oauth_states USING btree (state_value, is_used);


--
-- Name: idx_otp_expires; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_otp_expires ON account.otp_codes USING btree (expires_at, is_used);


--
-- Name: idx_otp_user_purpose; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_otp_user_purpose ON account.otp_codes USING btree (user_id, purpose, is_used);


--
-- Name: idx_rp_role; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_rp_role ON account.role_permissions USING btree (role_id);


--
-- Name: idx_uoa_provider_code; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_uoa_provider_code ON account.user_oauth_accounts USING btree (provider_code);


--
-- Name: idx_uoa_provider_user; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_uoa_provider_user ON account.user_oauth_accounts USING btree (provider_id, provider_user_id);


--
-- Name: idx_uoa_user_id; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_uoa_user_id ON account.user_oauth_accounts USING btree (user_id);


--
-- Name: idx_ur_role; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_ur_role ON account.user_roles USING btree (role_id);


--
-- Name: idx_ur_user; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_ur_user ON account.user_roles USING btree (user_id);


--
-- Name: idx_users_active; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_users_active ON account.users USING btree (is_active, deleted_at);


--
-- Name: idx_users_auth_provider; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_users_auth_provider ON account.users USING btree (auth_provider);


--
-- Name: idx_users_email; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_users_email ON account.users USING btree (email);


--
-- Name: idx_users_has_password; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_users_has_password ON account.users USING btree (has_password);


--
-- Name: idx_users_username; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_users_username ON account.users USING btree (username);


--
-- Name: idx_ut_expires; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_ut_expires ON account.user_tokens USING btree (expires_at, is_revoked);


--
-- Name: idx_ut_token_value; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_ut_token_value ON account.user_tokens USING btree (token_value);


--
-- Name: idx_ut_user_type; Type: INDEX; Schema: account; Owner: admin
--

CREATE INDEX idx_ut_user_type ON account.user_tokens USING btree (user_id, token_type, is_revoked);


--
-- Name: uq_avatar_one_active; Type: INDEX; Schema: account; Owner: admin
--

CREATE UNIQUE INDEX uq_avatar_one_active ON account.user_avatars USING btree (user_id) WHERE is_active;


--
-- Name: idx_attendances_employee; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_attendances_employee ON fin.attendances USING btree (employee_id);


--
-- Name: idx_eba_employee; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_eba_employee ON fin.employee_bank_accounts USING btree (employee_id);


--
-- Name: idx_iwl_batch; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_iwl_batch ON fin.inbound_webhook_log USING btree (transfer_batch_id);


--
-- Name: idx_iwl_status; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_iwl_status ON fin.inbound_webhook_log USING btree (processing_status);


--
-- Name: idx_overtime_approver; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_overtime_approver ON fin.overtime USING btree (approved_by);


--
-- Name: idx_overtime_employee; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_overtime_employee ON fin.overtime USING btree (employee_id);


--
-- Name: idx_payroll_details_payroll; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_payroll_details_payroll ON fin.payroll_details USING btree (payroll_id);


--
-- Name: idx_payroll_history_employee; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_payroll_history_employee ON fin.payroll_history USING btree (employee_id);


--
-- Name: idx_payroll_history_run; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_payroll_history_run ON fin.payroll_history USING btree (run_id);


--
-- Name: idx_payroll_runs_dept; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_payroll_runs_dept ON fin.payroll_runs USING btree (department_id);


--
-- Name: idx_payroll_runs_period; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_payroll_runs_period ON fin.payroll_runs USING btree (period_year, period_month);


--
-- Name: idx_payroll_runs_saga; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_payroll_runs_saga ON fin.payroll_runs USING btree (saga_id);


--
-- Name: idx_payroll_runs_status; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_payroll_runs_status ON fin.payroll_runs USING btree (status);


--
-- Name: idx_ptb_bank_batch_id; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_ptb_bank_batch_id ON fin.payroll_transfer_batches USING btree (bank_batch_id);


--
-- Name: idx_ptb_run; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_ptb_run ON fin.payroll_transfer_batches USING btree (run_id);


--
-- Name: idx_ptb_saga; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_ptb_saga ON fin.payroll_transfer_batches USING btree (saga_id);


--
-- Name: idx_ptb_status; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_ptb_status ON fin.payroll_transfer_batches USING btree (status);


--
-- Name: idx_ptd_batch; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_ptd_batch ON fin.payroll_transfer_details USING btree (transfer_batch_id);


--
-- Name: idx_ptd_employee; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_ptd_employee ON fin.payroll_transfer_details USING btree (employee_id);


--
-- Name: idx_ptd_payroll; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_ptd_payroll ON fin.payroll_transfer_details USING btree (payroll_id);


--
-- Name: idx_ptd_status; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_ptd_status ON fin.payroll_transfer_details USING btree (transfer_batch_id, status);


--
-- Name: idx_trip_employee; Type: INDEX; Schema: fin; Owner: admin
--

CREATE INDEX idx_trip_employee ON fin.business_trip USING btree (employee_id);


--
-- Name: uq_company_default_account; Type: INDEX; Schema: fin; Owner: admin
--

CREATE UNIQUE INDEX uq_company_default_account ON fin.company_disbursement_accounts USING btree (COALESCE(department_id, '-1'::integer)) WHERE (is_default AND is_active);


--
-- Name: uq_employee_primary_account; Type: INDEX; Schema: fin; Owner: admin
--

CREATE UNIQUE INDEX uq_employee_primary_account ON fin.employee_bank_accounts USING btree (employee_id) WHERE (is_primary AND is_active);


--
-- Name: idx_emp_photo_employee; Type: INDEX; Schema: hr; Owner: admin
--

CREATE INDEX idx_emp_photo_employee ON hr.employee_photos USING btree (employee_id, created_at DESC) WHERE (deleted_at IS NULL);


--
-- Name: idx_employees_dept_status; Type: INDEX; Schema: hr; Owner: admin
--

CREATE INDEX idx_employees_dept_status ON hr.employees USING btree (department_id, employment_status, employee_id);


--
-- Name: uq_emp_photo_current; Type: INDEX; Schema: hr; Owner: admin
--

CREATE UNIQUE INDEX uq_emp_photo_current ON hr.employee_photos USING btree (employee_id) WHERE is_current;


--
-- Name: uq_employee_bank_accounts_one_primary; Type: INDEX; Schema: hr; Owner: admin
--

CREATE UNIQUE INDEX uq_employee_bank_accounts_one_primary ON hr.employee_bank_accounts USING btree (employee_id) WHERE (is_primary = true);


--
-- Name: idx_quiz_employees_dept_status; Type: INDEX; Schema: quiz; Owner: admin
--

CREATE INDEX idx_quiz_employees_dept_status ON quiz.employees USING btree (department_id, employment_status, employee_id);


--
-- Name: uq_quiz_employee_bank_accounts_one_primary; Type: INDEX; Schema: quiz; Owner: admin
--

CREATE UNIQUE INDEX uq_quiz_employee_bank_accounts_one_primary ON quiz.employee_bank_accounts USING btree (employee_id) WHERE (is_primary = true);


--
-- Name: idx_payroll_outbox_pending; Type: INDEX; Schema: saga; Owner: admin
--

CREATE INDEX idx_payroll_outbox_pending ON saga.kafka_outbox_events USING btree (status, created_at) WHERE ((status)::text = 'PENDING'::text);


--
-- Name: idx_saga_tasks_assignee; Type: INDEX; Schema: saga; Owner: admin
--

CREATE INDEX idx_saga_tasks_assignee ON saga.saga_tasks USING btree (assigned_to_emp_id);


--
-- Name: idx_saga_tasks_saga; Type: INDEX; Schema: saga; Owner: admin
--

CREATE INDEX idx_saga_tasks_saga ON saga.saga_tasks USING btree (saga_id);


--
-- Name: idx_sta_task; Type: INDEX; Schema: saga; Owner: admin
--

CREATE INDEX idx_sta_task ON saga.saga_task_attempts USING btree (task_id);


--
-- Name: bank_api_credentials trg_bank_cred_updated_at; Type: TRIGGER; Schema: fin; Owner: admin
--

CREATE TRIGGER trg_bank_cred_updated_at BEFORE UPDATE ON fin.bank_api_credentials FOR EACH ROW EXECUTE FUNCTION fin.set_updated_at();


--
-- Name: company_disbursement_accounts trg_cda_updated_at; Type: TRIGGER; Schema: fin; Owner: admin
--

CREATE TRIGGER trg_cda_updated_at BEFORE UPDATE ON fin.company_disbursement_accounts FOR EACH ROW EXECUTE FUNCTION fin.set_updated_at();


--
-- Name: employee_bank_accounts trg_eba_updated_at; Type: TRIGGER; Schema: fin; Owner: admin
--

CREATE TRIGGER trg_eba_updated_at BEFORE UPDATE ON fin.employee_bank_accounts FOR EACH ROW EXECUTE FUNCTION fin.set_updated_at();


--
-- Name: payroll_history trg_ph_updated_at; Type: TRIGGER; Schema: fin; Owner: admin
--

CREATE TRIGGER trg_ph_updated_at BEFORE UPDATE ON fin.payroll_history FOR EACH ROW EXECUTE FUNCTION fin.set_updated_at();


--
-- Name: payroll_runs trg_pr_updated_at; Type: TRIGGER; Schema: fin; Owner: admin
--

CREATE TRIGGER trg_pr_updated_at BEFORE UPDATE ON fin.payroll_runs FOR EACH ROW EXECUTE FUNCTION fin.set_updated_at();


--
-- Name: payroll_transfer_batches trg_ptb_updated_at; Type: TRIGGER; Schema: fin; Owner: admin
--

CREATE TRIGGER trg_ptb_updated_at BEFORE UPDATE ON fin.payroll_transfer_batches FOR EACH ROW EXECUTE FUNCTION fin.set_updated_at();


--
-- Name: payroll_transfer_details trg_ptd_updated_at; Type: TRIGGER; Schema: fin; Owner: admin
--

CREATE TRIGGER trg_ptd_updated_at BEFORE UPDATE ON fin.payroll_transfer_details FOR EACH ROW EXECUTE FUNCTION fin.set_updated_at();


--
-- Name: payroll_transfer_details trg_sync_payroll_history_status; Type: TRIGGER; Schema: fin; Owner: admin
--

CREATE TRIGGER trg_sync_payroll_history_status AFTER UPDATE ON fin.payroll_transfer_details FOR EACH ROW EXECUTE FUNCTION fin.sync_payroll_history_status();


--
-- Name: payroll_transfer_details trg_sync_transfer_batch_counters; Type: TRIGGER; Schema: fin; Owner: admin
--

CREATE TRIGGER trg_sync_transfer_batch_counters AFTER UPDATE ON fin.payroll_transfer_details FOR EACH ROW EXECUTE FUNCTION fin.sync_transfer_batch_counters();


--
-- Name: employee_bank_accounts trg_employee_bank_accounts_set_updated_at; Type: TRIGGER; Schema: hr; Owner: admin
--

CREATE TRIGGER trg_employee_bank_accounts_set_updated_at BEFORE UPDATE ON hr.employee_bank_accounts FOR EACH ROW EXECUTE FUNCTION hr.set_updated_at();


--
-- Name: employees trg_employees_set_updated_at; Type: TRIGGER; Schema: hr; Owner: admin
--

CREATE TRIGGER trg_employees_set_updated_at BEFORE UPDATE ON hr.employees FOR EACH ROW EXECUTE FUNCTION hr.set_updated_at();


--
-- Name: employees trg_employees_updated_at; Type: TRIGGER; Schema: hr; Owner: admin
--

CREATE TRIGGER trg_employees_updated_at BEFORE UPDATE ON hr.employees FOR EACH ROW EXECUTE FUNCTION fin.set_updated_at();


--
-- Name: employees trg_employees_set_updated_at; Type: TRIGGER; Schema: quiz; Owner: admin
--

CREATE TRIGGER trg_employees_set_updated_at BEFORE UPDATE ON quiz.employees FOR EACH ROW EXECUTE FUNCTION quiz.set_updated_at();


--
-- Name: employee_bank_accounts trg_quiz_employee_bank_accounts_set_updated_at; Type: TRIGGER; Schema: quiz; Owner: admin
--

CREATE TRIGGER trg_quiz_employee_bank_accounts_set_updated_at BEFORE UPDATE ON quiz.employee_bank_accounts FOR EACH ROW EXECUTE FUNCTION quiz.set_updated_at();


--
-- Name: saga_instances trg_saga_instances_updated_at; Type: TRIGGER; Schema: saga; Owner: admin
--

CREATE TRIGGER trg_saga_instances_updated_at BEFORE UPDATE ON saga.saga_instances FOR EACH ROW EXECUTE FUNCTION fin.set_updated_at();


--
-- Name: audit_logs fk_al_user; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.audit_logs
    ADD CONSTRAINT fk_al_user FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE SET NULL;


--
-- Name: user_avatars fk_avatar_employee; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_avatars
    ADD CONSTRAINT fk_avatar_employee FOREIGN KEY (user_id) REFERENCES hr.employees(user_id) ON DELETE CASCADE;


--
-- Name: oauth_states fk_oauth_states_user; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.oauth_states
    ADD CONSTRAINT fk_oauth_states_user FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE;


--
-- Name: oauth_clients fk_oc_created_by; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.oauth_clients
    ADD CONSTRAINT fk_oc_created_by FOREIGN KEY (created_by) REFERENCES account.users(user_id);


--
-- Name: otp_codes fk_otp_user; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.otp_codes
    ADD CONSTRAINT fk_otp_user FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE;


--
-- Name: role_permissions fk_rp_permission; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.role_permissions
    ADD CONSTRAINT fk_rp_permission FOREIGN KEY (permission_id) REFERENCES account.permissions(permission_id) ON DELETE CASCADE;


--
-- Name: role_permissions fk_rp_role; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.role_permissions
    ADD CONSTRAINT fk_rp_role FOREIGN KEY (role_id) REFERENCES account.roles(role_id) ON DELETE CASCADE;


--
-- Name: user_oauth_accounts fk_uoa_provider; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_oauth_accounts
    ADD CONSTRAINT fk_uoa_provider FOREIGN KEY (provider_id) REFERENCES account.oauth_providers(provider_id) ON DELETE RESTRICT;


--
-- Name: user_oauth_accounts fk_uoa_user; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_oauth_accounts
    ADD CONSTRAINT fk_uoa_user FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE;


--
-- Name: user_roles fk_ur_role; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_roles
    ADD CONSTRAINT fk_ur_role FOREIGN KEY (role_id) REFERENCES account.roles(role_id) ON DELETE CASCADE;


--
-- Name: user_roles fk_ur_user; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_roles
    ADD CONSTRAINT fk_ur_user FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE;


--
-- Name: user_tokens fk_ut_user; Type: FK CONSTRAINT; Schema: account; Owner: admin
--

ALTER TABLE ONLY account.user_tokens
    ADD CONSTRAINT fk_ut_user FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE;


--
-- Name: attendances fk_attendance_emp; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.attendances
    ADD CONSTRAINT fk_attendance_emp FOREIGN KEY (employee_id) REFERENCES hr.employees(employee_id) ON DELETE CASCADE;


--
-- Name: company_disbursement_accounts fk_cda_department; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.company_disbursement_accounts
    ADD CONSTRAINT fk_cda_department FOREIGN KEY (department_id) REFERENCES hr.departments(department_id) ON DELETE SET NULL;


--
-- Name: payroll_details fk_detail_payroll; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_details
    ADD CONSTRAINT fk_detail_payroll FOREIGN KEY (payroll_id) REFERENCES fin.payroll_history(payroll_id) ON DELETE CASCADE;


--
-- Name: employee_bank_accounts fk_eba_employee; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.employee_bank_accounts
    ADD CONSTRAINT fk_eba_employee FOREIGN KEY (employee_id) REFERENCES hr.employees(employee_id) ON DELETE CASCADE;


--
-- Name: inbound_webhook_log fk_iwl_batch; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.inbound_webhook_log
    ADD CONSTRAINT fk_iwl_batch FOREIGN KEY (transfer_batch_id) REFERENCES fin.payroll_transfer_batches(transfer_batch_id) ON DELETE SET NULL;


--
-- Name: overtime fk_overtime_emp; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.overtime
    ADD CONSTRAINT fk_overtime_emp FOREIGN KEY (employee_id) REFERENCES hr.employees(employee_id) ON DELETE CASCADE;


--
-- Name: overtime fk_overtime_mgr; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.overtime
    ADD CONSTRAINT fk_overtime_mgr FOREIGN KEY (approved_by) REFERENCES hr.employees(employee_id) ON DELETE SET NULL;


--
-- Name: payroll_history fk_payroll_emp; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_history
    ADD CONSTRAINT fk_payroll_emp FOREIGN KEY (employee_id) REFERENCES hr.employees(employee_id) ON DELETE CASCADE;


--
-- Name: payroll_history fk_ph_run; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_history
    ADD CONSTRAINT fk_ph_run FOREIGN KEY (run_id) REFERENCES fin.payroll_runs(run_id) ON DELETE SET NULL;


--
-- Name: payroll_runs fk_pr_approved_by; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_runs
    ADD CONSTRAINT fk_pr_approved_by FOREIGN KEY (approved_by) REFERENCES hr.employees(employee_id);


--
-- Name: payroll_runs fk_pr_department; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_runs
    ADD CONSTRAINT fk_pr_department FOREIGN KEY (department_id) REFERENCES hr.departments(department_id) ON DELETE SET NULL;


--
-- Name: payroll_runs fk_pr_generated_by; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_runs
    ADD CONSTRAINT fk_pr_generated_by FOREIGN KEY (generated_by) REFERENCES hr.employees(employee_id);


--
-- Name: payroll_runs fk_pr_saga; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_runs
    ADD CONSTRAINT fk_pr_saga FOREIGN KEY (saga_id) REFERENCES saga.saga_instances(saga_id) ON DELETE SET NULL;


--
-- Name: payroll_transfer_batches fk_ptb_run; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_transfer_batches
    ADD CONSTRAINT fk_ptb_run FOREIGN KEY (run_id) REFERENCES fin.payroll_runs(run_id) ON DELETE CASCADE;


--
-- Name: payroll_transfer_batches fk_ptb_saga; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_transfer_batches
    ADD CONSTRAINT fk_ptb_saga FOREIGN KEY (saga_id) REFERENCES saga.saga_instances(saga_id) ON DELETE SET NULL;


--
-- Name: payroll_transfer_details fk_ptd_batch; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_transfer_details
    ADD CONSTRAINT fk_ptd_batch FOREIGN KEY (transfer_batch_id) REFERENCES fin.payroll_transfer_batches(transfer_batch_id) ON DELETE CASCADE;


--
-- Name: payroll_transfer_details fk_ptd_employee; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_transfer_details
    ADD CONSTRAINT fk_ptd_employee FOREIGN KEY (employee_id) REFERENCES hr.employees(employee_id);


--
-- Name: payroll_transfer_details fk_ptd_payroll; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.payroll_transfer_details
    ADD CONSTRAINT fk_ptd_payroll FOREIGN KEY (payroll_id) REFERENCES fin.payroll_history(payroll_id) ON DELETE CASCADE;


--
-- Name: business_trip fk_trip_emp; Type: FK CONSTRAINT; Schema: fin; Owner: admin
--

ALTER TABLE ONLY fin.business_trip
    ADD CONSTRAINT fk_trip_emp FOREIGN KEY (employee_id) REFERENCES hr.employees(employee_id) ON DELETE CASCADE;


--
-- Name: countries fk_countries_region; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.countries
    ADD CONSTRAINT fk_countries_region FOREIGN KEY (region_id) REFERENCES hr.regions(region_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: departments fk_departments_location; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.departments
    ADD CONSTRAINT fk_departments_location FOREIGN KEY (location_id) REFERENCES hr.locations(location_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: dependents fk_dependents_emp; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.dependents
    ADD CONSTRAINT fk_dependents_emp FOREIGN KEY (employee_id) REFERENCES hr.employees(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_photos fk_emp_photo_by; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employee_photos
    ADD CONSTRAINT fk_emp_photo_by FOREIGN KEY (uploaded_by) REFERENCES account.users(user_id) ON DELETE SET NULL;


--
-- Name: employee_photos fk_emp_photo_emp; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employee_photos
    ADD CONSTRAINT fk_emp_photo_emp FOREIGN KEY (employee_id) REFERENCES hr.employees(employee_id) ON DELETE CASCADE;


--
-- Name: employee_bank_accounts fk_employee_bank_accounts_employee; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employee_bank_accounts
    ADD CONSTRAINT fk_employee_bank_accounts_employee FOREIGN KEY (employee_id) REFERENCES hr.employees(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employees fk_employees_dept; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employees
    ADD CONSTRAINT fk_employees_dept FOREIGN KEY (department_id) REFERENCES hr.departments(department_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: employees fk_employees_job; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employees
    ADD CONSTRAINT fk_employees_job FOREIGN KEY (job_id) REFERENCES hr.jobs(job_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: employees fk_employees_manager; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employees
    ADD CONSTRAINT fk_employees_manager FOREIGN KEY (manager_id) REFERENCES hr.employees(employee_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: employees fk_employees_user; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.employees
    ADD CONSTRAINT fk_employees_user FOREIGN KEY (user_id) REFERENCES account.users(user_id);


--
-- Name: locations fk_locations_country; Type: FK CONSTRAINT; Schema: hr; Owner: admin
--

ALTER TABLE ONLY hr.locations
    ADD CONSTRAINT fk_locations_country FOREIGN KEY (country_id) REFERENCES hr.countries(country_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: inventories inventories_product_id_fkey; Type: FK CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.inventories
    ADD CONSTRAINT inventories_product_id_fkey FOREIGN KEY (product_id) REFERENCES oe.product_information(product_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: inventories inventories_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.inventories
    ADD CONSTRAINT inventories_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES oe.warehouses(warehouse_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES oe.orders(order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.order_items
    ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES oe.product_information(product_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: orders orders_customer_id_fkey; Type: FK CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.orders
    ADD CONSTRAINT orders_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES oe.customers(customer_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_descriptions product_descriptions_product_id_fkey; Type: FK CONSTRAINT; Schema: oe; Owner: admin
--

ALTER TABLE ONLY oe.product_descriptions
    ADD CONSTRAINT product_descriptions_product_id_fkey FOREIGN KEY (product_id) REFERENCES oe.product_information(product_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: countries fk_countries_region; Type: FK CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.countries
    ADD CONSTRAINT fk_countries_region FOREIGN KEY (region_id) REFERENCES quiz.regions(region_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: departments fk_departments_location; Type: FK CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.departments
    ADD CONSTRAINT fk_departments_location FOREIGN KEY (location_id) REFERENCES quiz.locations(location_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: locations fk_locations_country; Type: FK CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.locations
    ADD CONSTRAINT fk_locations_country FOREIGN KEY (country_id) REFERENCES quiz.countries(country_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: dependents fk_quiz_dependents_emp; Type: FK CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.dependents
    ADD CONSTRAINT fk_quiz_dependents_emp FOREIGN KEY (employee_id) REFERENCES quiz.employees(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_bank_accounts fk_quiz_employee_bank_accounts_employee; Type: FK CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.employee_bank_accounts
    ADD CONSTRAINT fk_quiz_employee_bank_accounts_employee FOREIGN KEY (employee_id) REFERENCES quiz.employees(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employees fk_quiz_employees_dept; Type: FK CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.employees
    ADD CONSTRAINT fk_quiz_employees_dept FOREIGN KEY (department_id) REFERENCES quiz.departments(department_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: employees fk_quiz_employees_job; Type: FK CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.employees
    ADD CONSTRAINT fk_quiz_employees_job FOREIGN KEY (job_id) REFERENCES quiz.jobs(job_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: employees fk_quiz_employees_manager; Type: FK CONSTRAINT; Schema: quiz; Owner: admin
--

ALTER TABLE ONLY quiz.employees
    ADD CONSTRAINT fk_quiz_employees_manager FOREIGN KEY (manager_id) REFERENCES quiz.employees(employee_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: kafka_outbox_events fk_outbox_saga; Type: FK CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.kafka_outbox_events
    ADD CONSTRAINT fk_outbox_saga FOREIGN KEY (saga_id) REFERENCES saga.saga_instances(saga_id) ON DELETE CASCADE;


--
-- Name: kafka_outbox_events fk_outbox_task; Type: FK CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.kafka_outbox_events
    ADD CONSTRAINT fk_outbox_task FOREIGN KEY (task_id) REFERENCES saga.saga_tasks(task_id) ON DELETE SET NULL;


--
-- Name: saga_tasks fk_st_assignee; Type: FK CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.saga_tasks
    ADD CONSTRAINT fk_st_assignee FOREIGN KEY (assigned_to_emp_id) REFERENCES hr.employees(employee_id) ON DELETE SET NULL;


--
-- Name: saga_tasks fk_st_saga; Type: FK CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.saga_tasks
    ADD CONSTRAINT fk_st_saga FOREIGN KEY (saga_id) REFERENCES saga.saga_instances(saga_id) ON DELETE CASCADE;


--
-- Name: saga_task_attempts fk_sta_task; Type: FK CONSTRAINT; Schema: saga; Owner: admin
--

ALTER TABLE ONLY saga.saga_task_attempts
    ADD CONSTRAINT fk_sta_task FOREIGN KEY (task_id) REFERENCES saga.saga_tasks(task_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict PYpv5dTLJlsRgYCXtLuryab9I93W29Adxv8KO4RGUeACZAfBib0WXEnyUvUe3LC


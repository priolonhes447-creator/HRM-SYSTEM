--
-- PostgreSQL database dump
--

\restrict WaffCqYqsr0daJcEmioxCnHdjZ8bZlGyNRvzHXiriy5EG1CicM5hxnnzdWbDKW4

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11

-- Started on 2026-12-06 20:28:13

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
-- TOC entry 250 (class 1255 OID 24843)
-- Name: enforce_unique_person_name(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.enforce_unique_person_name() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    normalized_name TEXT;
BEGIN
    normalized_name := LOWER(REGEXP_REPLACE(BTRIM(COALESCE(NEW.name, '')), '[[:space:]]+', ' ', 'g'));
    IF normalized_name = '' THEN
        RETURN NEW;
    END IF;

    PERFORM pg_advisory_xact_lock(19789, 1);

    IF TG_TABLE_NAME = 'employees' THEN
        IF EXISTS (
            SELECT 1
            FROM public.employees existing
            WHERE existing.id <> COALESCE(NEW.id, 0)
              AND LOWER(REGEXP_REPLACE(BTRIM(COALESCE(existing.name, '')), '[[:space:]]+', ' ', 'g')) = normalized_name
        ) THEN
            RAISE EXCEPTION 'DUPLICATE_PERSON_NAME: An employee with this name already exists in the system.'
                USING ERRCODE = '23505', CONSTRAINT = 'employees_name_unique';
        END IF;

        IF EXISTS (
            SELECT 1
            FROM public.users existing
            WHERE LOWER(REGEXP_REPLACE(BTRIM(COALESCE(existing.name, '')), '[[:space:]]+', ' ', 'g')) = normalized_name
              AND NOT (
                  (NULLIF(BTRIM(COALESCE(existing.employee_id, '')), '') IS NOT NULL AND existing.employee_id = NEW.employee_id)
                  OR (NULLIF(BTRIM(COALESCE(existing.email, '')), '') IS NOT NULL AND LOWER(BTRIM(existing.email)) = LOWER(BTRIM(COALESCE(NEW.email, ''))))
              )
        ) THEN
            RAISE EXCEPTION 'DUPLICATE_PERSON_NAME: A user account with this employee name already exists in the system.'
                USING ERRCODE = '23505', CONSTRAINT = 'employees_users_name_unique';
        END IF;

        IF EXISTS (
            SELECT 1
            FROM public.applicants existing
            WHERE LOWER(REGEXP_REPLACE(BTRIM(COALESCE(existing.name, '')), '[[:space:]]+', ' ', 'g')) = normalized_name
              AND NOT (
                  existing.status = 'Hired'
                  AND NULLIF(BTRIM(COALESCE(existing.email, '')), '') IS NOT NULL
                  AND LOWER(BTRIM(existing.email)) = LOWER(BTRIM(COALESCE(NEW.email, '')))
              )
        ) THEN
            RAISE EXCEPTION 'DUPLICATE_PERSON_NAME: An applicant with this name already exists in Recruitment records.'
                USING ERRCODE = '23505', CONSTRAINT = 'employees_applicants_name_unique';
        END IF;

    ELSIF TG_TABLE_NAME = 'users' THEN
        IF EXISTS (
            SELECT 1
            FROM public.users existing
            WHERE existing.id <> COALESCE(NEW.id, 0)
              AND LOWER(REGEXP_REPLACE(BTRIM(COALESCE(existing.name, '')), '[[:space:]]+', ' ', 'g')) = normalized_name
        ) THEN
            RAISE EXCEPTION 'DUPLICATE_PERSON_NAME: A user account with this employee name already exists in the system.'
                USING ERRCODE = '23505', CONSTRAINT = 'users_name_unique';
        END IF;

        IF EXISTS (
            SELECT 1
            FROM public.employees existing
            WHERE LOWER(REGEXP_REPLACE(BTRIM(COALESCE(existing.name, '')), '[[:space:]]+', ' ', 'g')) = normalized_name
              AND NOT (
                  (NULLIF(BTRIM(COALESCE(existing.employee_id, '')), '') IS NOT NULL AND existing.employee_id = NEW.employee_id)
                  OR (NULLIF(BTRIM(COALESCE(existing.email, '')), '') IS NOT NULL AND LOWER(BTRIM(existing.email)) = LOWER(BTRIM(COALESCE(NEW.email, ''))))
              )
        ) THEN
            RAISE EXCEPTION 'DUPLICATE_PERSON_NAME: An employee with this name already exists in the system.'
                USING ERRCODE = '23505', CONSTRAINT = 'users_employees_name_unique';
        END IF;

    ELSIF TG_TABLE_NAME = 'applicants' THEN
        IF EXISTS (
            SELECT 1
            FROM public.applicants existing
            WHERE existing.id <> COALESCE(NEW.id, 0)
              AND LOWER(REGEXP_REPLACE(BTRIM(COALESCE(existing.name, '')), '[[:space:]]+', ' ', 'g')) = normalized_name
        ) THEN
            RAISE EXCEPTION 'DUPLICATE_PERSON_NAME: An applicant with this name already exists in Recruitment records.'
                USING ERRCODE = '23505', CONSTRAINT = 'applicants_name_unique';
        END IF;

        IF EXISTS (
            SELECT 1
            FROM public.employees existing
            WHERE LOWER(REGEXP_REPLACE(BTRIM(COALESCE(existing.name, '')), '[[:space:]]+', ' ', 'g')) = normalized_name
              AND NOT (
                  NEW.status = 'Hired'
                  AND NULLIF(BTRIM(COALESCE(NEW.email, '')), '') IS NOT NULL
                  AND LOWER(BTRIM(existing.email)) = LOWER(BTRIM(NEW.email))
              )
        ) THEN
            RAISE EXCEPTION 'DUPLICATE_PERSON_NAME: An employee with this name already exists in the system.'
                USING ERRCODE = '23505', CONSTRAINT = 'applicants_employees_name_unique';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.enforce_unique_person_name() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 226 (class 1259 OID 16465)
-- Name: announcement_reads; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.announcement_reads (
    id integer NOT NULL,
    user_id integer NOT NULL,
    announcement_id integer NOT NULL,
    read_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.announcement_reads OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16464)
-- Name: announcement_reads_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.announcement_reads_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.announcement_reads_id_seq OWNER TO postgres;

--
-- TOC entry 5127 (class 0 OID 0)
-- Dependencies: 225
-- Name: announcement_reads_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.announcement_reads_id_seq OWNED BY public.announcement_reads.id;


--
-- TOC entry 224 (class 1259 OID 16454)
-- Name: announcements; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.announcements (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    content text NOT NULL,
    author character varying(100) DEFAULT 'HR'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.announcements OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16453)
-- Name: announcements_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.announcements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.announcements_id_seq OWNER TO postgres;

--
-- TOC entry 5128 (class 0 OID 0)
-- Dependencies: 223
-- Name: announcements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.announcements_id_seq OWNED BY public.announcements.id;


--
-- TOC entry 222 (class 1259 OID 16437)
-- Name: applicants; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.applicants (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    surname character varying(100) DEFAULT ''::character varying,
    middle_name character varying(100) DEFAULT ''::character varying,
    first_name character varying(100) DEFAULT ''::character varying,
    "position" character varying(100),
    email character varying(100) DEFAULT ''::character varying,
    phone character varying(50) DEFAULT ''::character varying,
    applied_date character varying(20) NOT NULL,
    status character varying(20) DEFAULT 'New'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    department character varying(100) DEFAULT 'General'::character varying,
    gender character varying(20) DEFAULT ''::character varying,
    address text DEFAULT ''::text,
    date_of_birth character varying(20) DEFAULT ''::character varying,
    age integer DEFAULT 0,
    place_of_birth character varying(100) DEFAULT ''::character varying,
    tin character varying(50) DEFAULT ''::character varying,
    civil_status character varying(20) DEFAULT ''::character varying,
    emergency_contact character varying(150) DEFAULT ''::character varying,
    emergency_contact_name character varying(100) DEFAULT ''::character varying,
    emergency_contact_phone character varying(50) DEFAULT ''::character varying,
    id_photo_path character varying(100) DEFAULT ''::character varying,
    id_picture_path character varying(100) DEFAULT ''::character varying,
    resume_path character varying(100) DEFAULT ''::character varying,
    comments text DEFAULT ''::text,
    sss_number character varying(50) DEFAULT ''::character varying,
    pag_ibig_number character varying(50) DEFAULT ''::character varying,
    nbi_number character varying(50) DEFAULT ''::character varying,
    sss_photo_path character varying(100) DEFAULT ''::character varying,
    pag_ibig_photo_path character varying(100) DEFAULT ''::character varying,
    nbi_photo_path character varying(100) DEFAULT ''::character varying,
    health_card_photo_path character varying(100) DEFAULT ''::character varying,
    psa_photo_path character varying(100) DEFAULT ''::character varying,
    CONSTRAINT applicants_status_check CHECK (((status)::text = ANY ((ARRAY['New'::character varying, 'Interviewing'::character varying, 'Hired'::character varying, 'Rejected'::character varying])::text[])))
);


ALTER TABLE public.applicants OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16436)
-- Name: applicants_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.applicants_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.applicants_id_seq OWNER TO postgres;

--
-- TOC entry 5129 (class 0 OID 0)
-- Dependencies: 221
-- Name: applicants_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.applicants_id_seq OWNED BY public.applicants.id;


--
-- TOC entry 234 (class 1259 OID 16557)
-- Name: attendance; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendance (
    id bigint NOT NULL,
    user_id integer NOT NULL,
    employee_id character varying(50) DEFAULT ''::character varying,
    date character varying(20) NOT NULL,
    clock_in character varying(30) DEFAULT ''::character varying,
    clock_out character varying(30) DEFAULT ''::character varying,
    status character varying(20) DEFAULT 'Present'::character varying,
    notes text DEFAULT ''::text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.attendance OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16556)
-- Name: attendance_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.attendance_id_seq OWNER TO postgres;

--
-- TOC entry 5130 (class 0 OID 0)
-- Dependencies: 233
-- Name: attendance_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_id_seq OWNED BY public.attendance.id;


--
-- TOC entry 238 (class 1259 OID 16596)
-- Name: employee_documents; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_documents (
    id bigint NOT NULL,
    user_id integer NOT NULL,
    employee_id character varying(50) DEFAULT ''::character varying,
    doc_type character varying(100) NOT NULL,
    title character varying(255) NOT NULL,
    description text DEFAULT ''::text,
    status character varying(20) DEFAULT 'Available'::character varying,
    file_url text DEFAULT ''::text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.employee_documents OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 16595)
-- Name: employee_documents_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_documents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.employee_documents_id_seq OWNER TO postgres;

--
-- TOC entry 5131 (class 0 OID 0)
-- Dependencies: 237
-- Name: employee_documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_documents_id_seq OWNED BY public.employee_documents.id;


--
-- TOC entry 220 (class 1259 OID 16407)
-- Name: employees; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employees (
    id integer NOT NULL,
    employee_id character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    department character varying(100) DEFAULT 'General'::character varying,
    role character varying(100) DEFAULT ''::character varying,
    status character varying(20) DEFAULT 'Active'::character varying,
    phone character varying(50) DEFAULT ''::character varying,
    address text DEFAULT ''::text,
    date_of_birth character varying(20) DEFAULT ''::character varying,
    gender character varying(20) DEFAULT ''::character varying,
    emergency_contact character varying(150) DEFAULT ''::character varying,
    age integer DEFAULT 0,
    place_of_birth character varying(100) DEFAULT ''::character varying,
    tin character varying(50) DEFAULT ''::character varying,
    civil_status character varying(20) DEFAULT ''::character varying,
    last_name character varying(50) DEFAULT ''::character varying,
    first_name character varying(50) DEFAULT ''::character varying,
    middle_name character varying(50) DEFAULT ''::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    bank_name character varying(100) DEFAULT ''::character varying,
    bank_account character varying(100) DEFAULT ''::character varying,
    sss_number character varying(50) DEFAULT ''::character varying,
    pag_ibig_number character varying(50) DEFAULT ''::character varying,
    nbi_number character varying(50) DEFAULT ''::character varying,
    emergency_contact_name character varying(100) DEFAULT ''::character varying,
    emergency_contact_phone character varying(50) DEFAULT ''::character varying,
    id_photo_path character varying(100) DEFAULT ''::character varying,
    id_picture_path character varying(100) DEFAULT ''::character varying,
    resume_path character varying(100) DEFAULT ''::character varying,
    sss_photo_path character varying(100) DEFAULT ''::character varying,
    pag_ibig_photo_path character varying(100) DEFAULT ''::character varying,
    nbi_photo_path character varying(100) DEFAULT ''::character varying,
    health_card_photo_path character varying(100) DEFAULT ''::character varying,
    psa_photo_path character varying(100) DEFAULT ''::character varying,
    applied_date character varying(20) DEFAULT ''::character varying,
    archived_at timestamp with time zone,
    archived_by bigint,
    comments text DEFAULT ''::text,
    certificate_received_at timestamp with time zone,
    contract_signed_photo_path character varying(100) DEFAULT ''::character varying,
    medical_document_path character varying(100) DEFAULT ''::character varying,
    CONSTRAINT employees_status_check CHECK (((status)::text = ANY ((ARRAY['Active'::character varying, 'On Leave'::character varying, 'Onboarding'::character varying, 'Inactive'::character varying, 'Complete'::character varying, 'Unhired'::character varying])::text[])))
);


ALTER TABLE public.employees OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16406)
-- Name: employees_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employees_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.employees_id_seq OWNER TO postgres;

--
-- TOC entry 5132 (class 0 OID 0)
-- Dependencies: 219
-- Name: employees_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employees_id_seq OWNED BY public.employees.id;


--
-- TOC entry 240 (class 1259 OID 16622)
-- Name: interviews; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.interviews (
    id bigint NOT NULL,
    applicant_id integer NOT NULL,
    scheduled_at timestamp without time zone NOT NULL,
    interviewer character varying(100) NOT NULL,
    interview_type character varying(30) DEFAULT 'In person'::character varying NOT NULL,
    location text DEFAULT ''::text,
    notes text DEFAULT ''::text,
    status character varying(50) DEFAULT 'Scheduled'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    stage character varying(50) DEFAULT 'First Interview'::character varying,
    availability_token_hash text,
    availability_response character varying(20) DEFAULT 'Not Requested'::character varying NOT NULL,
    availability_responded_at timestamp without time zone,
    CONSTRAINT interviews_interview_type_check CHECK (((interview_type)::text = ANY ((ARRAY['In person'::character varying, 'Video'::character varying, 'Phone'::character varying])::text[]))),
    CONSTRAINT interviews_status_check CHECK (((status)::text = ANY ((ARRAY['Scheduled'::character varying, 'Completed'::character varying, 'Cancelled'::character varying, 'No Show'::character varying, 'Did Not Pass the Interview'::character varying])::text[])))
);


ALTER TABLE public.interviews OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 16621)
-- Name: interviews_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.interviews_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.interviews_id_seq OWNER TO postgres;

--
-- TOC entry 5133 (class 0 OID 0)
-- Dependencies: 239
-- Name: interviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.interviews_id_seq OWNED BY public.interviews.id;


--
-- TOC entry 248 (class 1259 OID 33110)
-- Name: job_postings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.job_postings (
    id character varying(64) NOT NULL,
    title character varying(160) NOT NULL,
    company character varying(160) NOT NULL,
    sector character varying(160) NOT NULL,
    employment_type character varying(80) NOT NULL,
    experience_level character varying(80) NOT NULL,
    description text NOT NULL,
    skills jsonb DEFAULT '[]'::jsonb NOT NULL,
    tasks jsonb DEFAULT '[]'::jsonb NOT NULL,
    featured boolean DEFAULT false NOT NULL,
    published boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    hiring boolean DEFAULT true NOT NULL
);


ALTER TABLE public.job_postings OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 33126)
-- Name: job_website_settings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.job_website_settings (
    id smallint NOT NULL,
    application_url text DEFAULT ''::text NOT NULL,
    brand_name character varying(100) DEFAULT 'Toursphere'::character varying NOT NULL,
    primary_color character varying(7) DEFAULT '#008ff0'::character varying NOT NULL,
    accent_color character varying(7) DEFAULT '#063777'::character varying NOT NULL,
    background_color character varying(7) DEFAULT '#f5fbff'::character varying NOT NULL,
    text_color character varying(7) DEFAULT '#083777'::character varying NOT NULL,
    hero_image_url text DEFAULT ''::text NOT NULL,
    show_hero boolean DEFAULT true NOT NULL,
    show_requirements boolean DEFAULT true NOT NULL,
    seeded_jobs boolean DEFAULT false NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT job_website_settings_id_check CHECK ((id = 1))
);


ALTER TABLE public.job_website_settings OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 16537)
-- Name: leave_requests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.leave_requests (
    id bigint NOT NULL,
    user_id integer NOT NULL,
    employee_id character varying(50) DEFAULT ''::character varying,
    leave_type character varying(20) NOT NULL,
    start_date character varying(20) NOT NULL,
    end_date character varying(20) NOT NULL,
    days_count integer DEFAULT 1,
    reason text DEFAULT ''::text,
    status character varying(20) DEFAULT 'Pending'::character varying,
    admin_remarks text DEFAULT ''::text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.leave_requests OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16536)
-- Name: leave_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.leave_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.leave_requests_id_seq OWNER TO postgres;

--
-- TOC entry 5134 (class 0 OID 0)
-- Dependencies: 231
-- Name: leave_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.leave_requests_id_seq OWNED BY public.leave_requests.id;


--
-- TOC entry 244 (class 1259 OID 24873)
-- Name: login_verifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.login_verifications (
    id bigint NOT NULL,
    user_id integer NOT NULL,
    challenge_hash character(64) NOT NULL,
    otp_hash character varying(255) NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.login_verifications OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 24872)
-- Name: login_verifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.login_verifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.login_verifications_id_seq OWNER TO postgres;

--
-- TOC entry 5135 (class 0 OID 0)
-- Dependencies: 243
-- Name: login_verifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.login_verifications_id_seq OWNED BY public.login_verifications.id;


--
-- TOC entry 228 (class 1259 OID 16485)
-- Name: onboarding_tasks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.onboarding_tasks (
    id integer NOT NULL,
    employee_id integer NOT NULL,
    task character varying(255) NOT NULL,
    status character varying(20) DEFAULT 'Pending'::character varying,
    due_date character varying(20) DEFAULT ''::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT onboarding_tasks_status_check CHECK (((status)::text = ANY ((ARRAY['Pending'::character varying, 'In Progress'::character varying, 'Completed'::character varying])::text[])))
);


ALTER TABLE public.onboarding_tasks OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16484)
-- Name: onboarding_tasks_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.onboarding_tasks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.onboarding_tasks_id_seq OWNER TO postgres;

--
-- TOC entry 5136 (class 0 OID 0)
-- Dependencies: 227
-- Name: onboarding_tasks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.onboarding_tasks_id_seq OWNED BY public.onboarding_tasks.id;


--
-- TOC entry 230 (class 1259 OID 16518)
-- Name: password_resets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.password_resets (
    id bigint NOT NULL,
    user_id integer NOT NULL,
    otp_hash character varying(255) NOT NULL,
    reset_token_hash character varying(255),
    expires_at timestamp with time zone NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    verified_at timestamp with time zone,
    used_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.password_resets OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16512)
-- Name: password_resets_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.password_resets_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.password_resets_id_seq OWNER TO postgres;

--
-- TOC entry 5137 (class 0 OID 0)
-- Dependencies: 229
-- Name: password_resets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.password_resets_id_seq OWNED BY public.password_resets.id;


--
-- TOC entry 236 (class 1259 OID 16577)
-- Name: payslips; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payslips (
    id bigint NOT NULL,
    user_id integer NOT NULL,
    employee_id character varying(50) DEFAULT ''::character varying,
    pay_period character varying(100) NOT NULL,
    pay_date character varying(20) NOT NULL,
    basic_salary numeric(12,2) DEFAULT 0,
    allowances numeric(12,2) DEFAULT 0,
    deductions numeric(12,2) DEFAULT 0,
    net_pay numeric(12,2) DEFAULT 0,
    status character varying(20) DEFAULT 'Paid'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.payslips OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16576)
-- Name: payslips_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.payslips_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.payslips_id_seq OWNER TO postgres;

--
-- TOC entry 5138 (class 0 OID 0)
-- Dependencies: 235
-- Name: payslips_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.payslips_id_seq OWNED BY public.payslips.id;


--
-- TOC entry 242 (class 1259 OID 24831)
-- Name: system_activities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_activities (
    id bigint NOT NULL,
    actor_id bigint,
    actor_name character varying(150) NOT NULL,
    actor_role character varying(50) DEFAULT ''::character varying,
    activity character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.system_activities OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 24830)
-- Name: system_activities_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.system_activities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_activities_id_seq OWNER TO postgres;

--
-- TOC entry 5139 (class 0 OID 0)
-- Dependencies: 241
-- Name: system_activities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.system_activities_id_seq OWNED BY public.system_activities.id;


--
-- TOC entry 247 (class 1259 OID 33100)
-- Name: temp_removed_employee_users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.temp_removed_employee_users (
    id integer,
    email character varying(100),
    password character varying(255),
    role character varying(20),
    name character varying(100),
    "position" character varying(100),
    department character varying(100),
    employee_id character varying(50),
    created_at timestamp with time zone
);


ALTER TABLE public.temp_removed_employee_users OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 33092)
-- Name: temp_removed_employees; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.temp_removed_employees (
    id integer,
    employee_id character varying(50),
    name character varying(100),
    email character varying(100),
    department character varying(100),
    role character varying(100),
    status character varying(20),
    phone character varying(50),
    address text,
    date_of_birth character varying(20),
    gender character varying(20),
    emergency_contact character varying(150),
    age integer,
    place_of_birth character varying(100),
    tin character varying(50),
    civil_status character varying(20),
    last_name character varying(50),
    first_name character varying(50),
    middle_name character varying(50),
    created_at timestamp with time zone,
    bank_name character varying(100),
    bank_account character varying(100),
    sss_number character varying(50),
    pag_ibig_number character varying(50),
    nbi_number character varying(50),
    emergency_contact_name character varying(100),
    emergency_contact_phone character varying(50),
    id_photo_path character varying(100),
    id_picture_path character varying(100),
    resume_path character varying(100),
    sss_photo_path character varying(100),
    pag_ibig_photo_path character varying(100),
    nbi_photo_path character varying(100),
    health_card_photo_path character varying(100),
    psa_photo_path character varying(100),
    applied_date character varying(20),
    archived_at timestamp with time zone,
    archived_by bigint,
    comments text,
    certificate_received_at timestamp with time zone,
    contract_signed_photo_path character varying(100)
);


ALTER TABLE public.temp_removed_employees OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 33097)
-- Name: temp_removed_onboarding_tasks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.temp_removed_onboarding_tasks (
    id integer,
    employee_id integer,
    task character varying(255),
    status character varying(20),
    due_date character varying(20),
    created_at timestamp with time zone
);


ALTER TABLE public.temp_removed_onboarding_tasks OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 16389)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    email character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    role character varying(20) DEFAULT 'employee'::character varying NOT NULL,
    name character varying(100) NOT NULL,
    "position" character varying(100) DEFAULT ''::character varying,
    department character varying(100) DEFAULT ''::character varying,
    employee_id character varying(50),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT users_role_check CHECK (((role)::text = ANY ((ARRAY['admin'::character varying, 'hr'::character varying, 'employee'::character varying])::text[])))
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 16388)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- TOC entry 5140 (class 0 OID 0)
-- Dependencies: 217
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 4802 (class 2604 OID 16468)
-- Name: announcement_reads id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads ALTER COLUMN id SET DEFAULT nextval('public.announcement_reads_id_seq'::regclass);


--
-- TOC entry 4799 (class 2604 OID 16457)
-- Name: announcements id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcements ALTER COLUMN id SET DEFAULT nextval('public.announcements_id_seq'::regclass);


--
-- TOC entry 4768 (class 2604 OID 16440)
-- Name: applicants id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.applicants ALTER COLUMN id SET DEFAULT nextval('public.applicants_id_seq'::regclass);


--
-- TOC entry 4818 (class 2604 OID 16560)
-- Name: attendance id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance ALTER COLUMN id SET DEFAULT nextval('public.attendance_id_seq'::regclass);


--
-- TOC entry 4833 (class 2604 OID 16599)
-- Name: employee_documents id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_documents ALTER COLUMN id SET DEFAULT nextval('public.employee_documents_id_seq'::regclass);


--
-- TOC entry 4732 (class 2604 OID 16410)
-- Name: employees id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees ALTER COLUMN id SET DEFAULT nextval('public.employees_id_seq'::regclass);


--
-- TOC entry 4839 (class 2604 OID 16625)
-- Name: interviews id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.interviews ALTER COLUMN id SET DEFAULT nextval('public.interviews_id_seq'::regclass);


--
-- TOC entry 4811 (class 2604 OID 16540)
-- Name: leave_requests id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_requests ALTER COLUMN id SET DEFAULT nextval('public.leave_requests_id_seq'::regclass);


--
-- TOC entry 4850 (class 2604 OID 24876)
-- Name: login_verifications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.login_verifications ALTER COLUMN id SET DEFAULT nextval('public.login_verifications_id_seq'::regclass);


--
-- TOC entry 4804 (class 2604 OID 16488)
-- Name: onboarding_tasks id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.onboarding_tasks ALTER COLUMN id SET DEFAULT nextval('public.onboarding_tasks_id_seq'::regclass);


--
-- TOC entry 4808 (class 2604 OID 16523)
-- Name: password_resets id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_resets ALTER COLUMN id SET DEFAULT nextval('public.password_resets_id_seq'::regclass);


--
-- TOC entry 4825 (class 2604 OID 16580)
-- Name: payslips id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payslips ALTER COLUMN id SET DEFAULT nextval('public.payslips_id_seq'::regclass);


--
-- TOC entry 4847 (class 2604 OID 24834)
-- Name: system_activities id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_activities ALTER COLUMN id SET DEFAULT nextval('public.system_activities_id_seq'::regclass);


--
-- TOC entry 4727 (class 2604 OID 16392)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 5098 (class 0 OID 16465)
-- Dependencies: 226
-- Data for Name: announcement_reads; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.announcement_reads (id, user_id, announcement_id, read_at) FROM stdin;
\.


--
-- TOC entry 5096 (class 0 OID 16454)
-- Dependencies: 224
-- Data for Name: announcements; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.announcements (id, title, content, author, created_at) FROM stdin;
3	Welcome to Our New Team Members	Please join us in welcoming the new hires joining the Engineering and Sales teams this month!	HR	2026-09-24 15:35:43.100574+08
1	Upcoming Town Hall Meeting	Join us this Friday at 3:00 PM for the quarterly review. Refreshments will be served!	Human Resources	2026-09-24 15:35:43.100574+08
2	New Office Hours	Effective next Monday, the office will open at 8:30 AM. Please adjust your schedules accordingly.	Human Resources	2026-09-24 15:35:43.100574+08
4	fgdgdfg	fdgfgfgdfgfdg	Admin	2026-10-07 11:01:20.392214+08
\.


--
-- TOC entry 5094 (class 0 OID 16437)
-- Dependencies: 222
-- Data for Name: applicants; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.applicants (id, name, surname, middle_name, first_name, "position", email, phone, applied_date, status, created_at, department, gender, address, date_of_birth, age, place_of_birth, tin, civil_status, emergency_contact, emergency_contact_name, emergency_contact_phone, id_photo_path, id_picture_path, resume_path, comments, sss_number, pag_ibig_number, nbi_number, sss_photo_path, pag_ibig_photo_path, nbi_photo_path, health_card_photo_path, psa_photo_path) FROM stdin;
24	Pash Nash Tash	Tash	Nash	Pash	Driver	nheston42@gmail.com	08948938473	2026-12-01	Hired	2026-12-01 12:04:34.733566+08	General	Male	243 Dama De Noche St	1995-10-25	31	QUEZOZ	4523542343	Single	Nhes Priolo - 09544565465	Nhes Priolo	09544565465	43b917f354e5ac2add6916f6e5995559.png	bee7353c39523262fe46d832b1b6f787.png	f1754d7cdc4b0a902bf30b2ce4631001.pdf		1231231	3432432434234		\N	\N	\N	\N	\N
\.


--
-- TOC entry 5106 (class 0 OID 16557)
-- Dependencies: 234
-- Data for Name: attendance; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.attendance (id, user_id, employee_id, date, clock_in, clock_out, status, notes, created_at) FROM stdin;
\.


--
-- TOC entry 5110 (class 0 OID 16596)
-- Dependencies: 238
-- Data for Name: employee_documents; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.employee_documents (id, user_id, employee_id, doc_type, title, description, status, file_url, created_at) FROM stdin;
\.


--
-- TOC entry 5092 (class 0 OID 16407)
-- Dependencies: 220
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.employees (id, employee_id, name, email, department, role, status, phone, address, date_of_birth, gender, emergency_contact, age, place_of_birth, tin, civil_status, last_name, first_name, middle_name, created_at, bank_name, bank_account, sss_number, pag_ibig_number, nbi_number, emergency_contact_name, emergency_contact_phone, id_photo_path, id_picture_path, resume_path, sss_photo_path, pag_ibig_photo_path, nbi_photo_path, health_card_photo_path, psa_photo_path, applied_date, archived_at, archived_by, comments, certificate_received_at, contract_signed_photo_path, medical_document_path) FROM stdin;
30	EMP001	Pash Nash Tash	nheston42@gmail.com	HR	Driver	Complete	08948938473	243 Dama De Noche St	1995-10-25	Male	Nhes Priolo - 09544565465	31	QUEZOZ	4523542343	Single	Tash	Pash	Nash	2026-12-01 12:16:22.015668+08			1231231	3432432434234		Nhes Priolo	09544565465	43b917f354e5ac2add6916f6e5995559.png	bee7353c39523262fe46d832b1b6f787.png	f1754d7cdc4b0a902bf30b2ce4631001.pdf			employee-30-nbi-af6d065c7a445cf2efa76a5a.png	employee-30-health-card-2988792cd21b04bf8b6e4263.png	employee-30-psa-08b2d4073d44280ca0412497.png	2026-12-01	\N	\N		\N	employee-30-contract-1fb593ab3e6279cfbf769655.png	employee-30-medical-document-c13624957bf431ffaa5cc28c.png
\.


--
-- TOC entry 5112 (class 0 OID 16622)
-- Dependencies: 240
-- Data for Name: interviews; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.interviews (id, applicant_id, scheduled_at, interviewer, interview_type, location, notes, status, created_at, stage, availability_token_hash, availability_response, availability_responded_at) FROM stdin;
13	24	2026-12-03 12:30:00	nhes	In person	Lower Ground Floor, Ever Gotesco Commonwealth	pen	Completed	2026-12-01 12:07:45.366784+08	First Interview	af4cb87aa90c92f4e61bc10b887f822045ba2831547330a1ec0a11a8477e9db6	Pending	\N
14	24	2026-12-19 12:30:00	Nhes Anthony N. Priolo	In person	Lower Ground Floor, Ever Gotesco Commonwealth	note	Completed	2026-12-01 12:15:15.299008+08	Final Interview	\N	Not Requested	\N
\.


--
-- TOC entry 5120 (class 0 OID 33110)
-- Dependencies: 248
-- Data for Name: job_postings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.job_postings (id, title, company, sector, employment_type, experience_level, description, skills, tasks, featured, published, created_at, updated_at, hiring) FROM stdin;
ops3	Team Leader	Toursphere	Team Supervision	Full-time	Supervisory	Guide operations staff, organize daily tasks, and support the team in meeting service standards.	["Team supervision", "Task coordination", "Problem solving"]	["Assign tasks and brief team members on daily priorities.", "Monitor progress and help staff resolve service concerns.", "Report operational updates and handover notes to management."]	f	t	2026-11-30 08:40:54.77943+08	2026-12-01 08:40:54.77943+08	t
ops4	Dispatcher	Toursphere	Dispatch Operations	Full-time	Experienced	Assign drivers and vehicles, monitor trip progress, and communicate schedule changes to the team.	["Dispatch coordination", "Schedule management", "Communication"]	["Match trip assignments with available drivers and vehicles.", "Monitor departures and trip updates throughout each shift.", "Communicate delays, changes, and service concerns to the operations team."]	f	t	2026-11-30 08:40:54.77943+08	2026-12-01 08:40:54.77943+08	t
ops5	Tour Coordinator	Toursphere	Tour Operations	Full-time	Experienced	Coordinate tour arrangements and work with drivers, guides, and service partners to keep trips organized.	["Tour coordination", "Itinerary planning", "Guest assistance"]	["Confirm trip arrangements and prepare tour schedules.", "Coordinate with drivers, guides, and service partners before departures.", "Assist guests and resolve concerns during scheduled tours."]	f	t	2026-11-29 08:40:54.77943+08	2026-12-01 08:40:54.77943+08	t
ops6	Reservations Officer	Toursphere	Bookings & Reservations	Full-time	Entry level	Handle booking inquiries, maintain reservation records, and confirm trip details with guests and operations staff.	["Booking management", "Customer service", "Record keeping"]	["Respond to booking inquiries and explain available tour options.", "Record reservation details and confirm booking requirements.", "Share confirmed schedules and passenger updates with operations staff."]	f	t	2026-11-29 08:40:54.77943+08	2026-12-01 08:40:54.77943+08	t
ops2	Operations Manager	Toursphere	Operations Management	Full-time	Management	Oversee daily travel operations, manage staff assignments, and keep services running smoothly.	["Operations planning", "People management", "Service quality"]	["Plan daily operations and allocate staff and vehicles.", "Monitor service quality and resolve operational concerns.", "Review team performance and coordinate improvements across departments."]	t	t	2026-12-01 08:40:54.77943+08	2026-12-01 09:13:37.25123+08	t
ops7	Fleet Supervisor	Toursphere	Fleet Operations	Full-time	Supervisory	Oversee vehicle readiness, maintenance schedules, and fleet records to support reliable daily trips.	["Fleet coordination", "Maintenance planning", "Safety checks"]	["Check vehicle availability and readiness for scheduled trips.", "Coordinate preventive maintenance and report vehicle concerns.", "Maintain fleet records and communicate availability to dispatch."]	f	t	2026-11-28 08:40:54.77943+08	2026-12-01 08:40:54.77943+08	t
ops8	Vehicle Mechanic	Toursphere	Vehicle Maintenance	Full-time	Skilled	Inspect, maintain, and repair tour vehicles to help keep the fleet safe and ready for service.	["Vehicle diagnostics", "Preventive maintenance", "Repair documentation"]	["Inspect vehicles and identify mechanical concerns.", "Perform scheduled maintenance and approved repairs.", "Document completed work and report vehicle readiness to the fleet supervisor."]	f	t	2026-11-28 08:40:54.77943+08	2026-12-01 08:40:54.77943+08	t
ops9	Operations Assistant	Toursphere	Operations Support	Full-time	Entry level	Support daily trip arrangements, prepare operational records, and assist the dispatch and coordination teams.	["Administrative support", "Trip documentation", "Coordination"]	["Prepare trip documents and keep operational records organized.", "Assist with staff schedules and daily trip arrangements.", "Relay updates and follow up on tasks with dispatch and tour coordinators."]	f	t	2026-11-27 08:40:54.77943+08	2026-12-01 08:40:54.77943+08	t
ops1	Driver	Toursphere	Transport Operations	Full-time	Experienced	Drive tour vehicles safely, follow assigned trip schedules, and help passengers travel comfortably.	["Safe driving", "Vehicle inspection", "Passenger assistance"]	["Inspect the assigned vehicle before and after each trip.", "Follow trip assignments and coordinate updates with the dispatcher.", "Assist passengers with boarding and luggage while following safety procedures."]	t	t	2026-12-01 08:40:54.77943+08	2026-12-01 09:13:35.768505+08	t
\.


--
-- TOC entry 5121 (class 0 OID 33126)
-- Dependencies: 249
-- Data for Name: job_website_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.job_website_settings (id, application_url, brand_name, primary_color, accent_color, background_color, text_color, hero_image_url, show_hero, show_requirements, seeded_jobs, updated_at) FROM stdin;
1		Toursphere	#008ff0	#063777	#f5fbff	#890b0b		t	t	t	2026-12-01 10:09:34.648205+08
\.


--
-- TOC entry 5104 (class 0 OID 16537)
-- Dependencies: 232
-- Data for Name: leave_requests; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.leave_requests (id, user_id, employee_id, leave_type, start_date, end_date, days_count, reason, status, admin_remarks, created_at) FROM stdin;
\.


--
-- TOC entry 5116 (class 0 OID 24873)
-- Dependencies: 244
-- Data for Name: login_verifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.login_verifications (id, user_id, challenge_hash, otp_hash, attempts, expires_at, used_at, created_at) FROM stdin;
64	10	54cc64be3e62c9469edc29114a184189c32c3b6dc7ebaa213c1194007adccf3b	$2y$10$t3.bp5rM73HS4neYRdcPoObJXmXUDy/iAhQW0ut8tZY8OO8NxBwPW	0	2026-11-07 09:05:07.393511+08	2026-11-07 09:03:11.896831+08	2026-11-07 09:00:07.393511+08
65	10	fb4e4eba206ea33dc38504888cb720fa5d74c54b17d2243f1674bf2ad0f85d44	$2y$10$a/dkJV200r1FOe8SNJj9keFKx0EjT.y95PW3VaoRK65S4yP/JBEra	0	2026-11-07 09:08:11.896831+08	2026-11-07 09:03:30.974056+08	2026-11-07 09:03:11.896831+08
66	4	433b62c1a2c30fe2dfcfad54e0a9b72d6cbde4b831c9b2fd2cb541c16d54d47e	$2y$10$NRgXmBjTEOVwHmT2AsrftO0mZJ5Tq21ZKomJMvhp2MO7Vi/fggnKa	0	2026-11-07 09:09:30.414075+08	2026-11-07 09:04:49.760857+08	2026-11-07 09:04:30.414075+08
67	4	c7664d258e97c53340f5cfcc328daadd1f40b0222514192570e38e9f223559c0	$2y$10$aFvP24glG2ArohqufZDN8eXjgv72AaSqNxYfLYfQfcvtKSS0/fGeG	0	2026-11-07 09:10:16.284773+08	2026-11-07 09:05:39.213222+08	2026-11-07 09:05:16.284773+08
68	4	ce04e578a8628ba37ffa5252a43d50ee6a13d516210aad7cefdd5b1f9a41e502	$2y$10$RJs0jMPaqt8ygo/Qn4wl/OO/MtfXNR.SW1uCe6VigYoQNHnoOp33O	0	2026-11-07 09:21:32.915226+08	2026-11-07 09:16:50.450844+08	2026-11-07 09:16:32.915226+08
69	10	2fe59fe758a142087a3baadff3f667112298fac45d6b217800c66462b7d98514	$2y$10$oMtLpfOPLEuDxS19pbaTaeWRNabu7Neyiy3Uz/rn3C2nD09vTX5Ie	0	2026-11-07 09:33:39.765609+08	2026-11-07 09:29:03.909783+08	2026-11-07 09:28:39.765609+08
70	4	3c727a43e492c76d506f5f3ba39b383ec1811a1023be86a4c099aff572a8f70a	$2y$10$6uzkYUMlj.XfskC4VcxzCeiqvoN6Sf5/nfItkwThSn93nKKKX/Vsq	0	2026-11-07 09:43:06.536654+08	2026-11-07 09:38:42.651592+08	2026-11-07 09:38:06.536654+08
71	10	a6114e7282a5f40fc73227dcc76900480357eae46b2752166fe7bf2212667890	$2y$10$rV09Eo7TgaWWNbjae2jhR.Ml8RUyYbceJHt7A6350oqRpKDYA4YJ2	0	2026-11-07 09:44:11.762678+08	2026-11-07 09:39:28.067647+08	2026-11-07 09:39:11.762678+08
72	10	84cca7f08e48717f16acbcc3ca344415c544006beaeff73644eaf1bdf4b63ff0	$2y$10$gBD6lhMpnSughZT2PRLwgeTy00pCRVASLSNIzSaoRbjme9CCl1pES	0	2026-11-07 09:51:27.305173+08	2026-11-07 09:46:47.388617+08	2026-11-07 09:46:27.305173+08
73	10	0a26cbe35c5c1b53af48f9695ac7e73f88850bc9e1fd37f67c3de365f457c6ae	$2y$10$.AidB6sDRShHgEWxWtLMn.QIDQNS.s74nmVeOuc1g4J0Pn5EbIBoG	0	2026-11-07 10:53:18.099073+08	2026-11-07 10:48:48.0203+08	2026-11-07 10:48:18.099073+08
74	4	50881adecf196f4f84ee44cf8fcdd522e3564dbf9450504107ebdf59a08c76c6	$2y$10$95LQGrjW9mVXOtFXwSgF6efn7nfOeAQ.XgNWyR4nDR80zM3CW9y8y	0	2026-11-07 10:55:01.960907+08	2026-11-07 10:50:29.878792+08	2026-11-07 10:50:01.960907+08
75	4	9a9b6f807170ef21091c9223fe06f2344821dee17df7789195575ad8f2228fc1	$2y$10$Sn0xba3KJnvCQcZCQwnLBe.lSE9iTA8.xuTJaRCUae68CE/DIIJgu	0	2026-11-07 11:29:01.115066+08	2026-11-07 11:24:21.030698+08	2026-11-07 11:24:01.115066+08
76	4	44b59f6b3c516b438cb0a55320f0bb9fb83ad7633ee798d9410ca826db7c246a	$2y$10$gK81lQNjI4GiEHSH.SU/gO6xINyhT///XFNezSP31D8MxVt3V78PG	0	2026-11-07 12:39:49.550823+08	2026-11-07 12:35:35.405124+08	2026-11-07 12:34:49.550823+08
77	10	d7f6a10d37c0d80913912b1ca22942fdd9f850d59c0ae327cb972628221a645a	$2y$10$1oy/I6XNRFukrGYELB/nUe990Xyuvw9CjvS9LDoKNYOIIF7qNxRom	0	2026-11-07 12:41:22.439161+08	2026-11-07 12:36:41.827992+08	2026-11-07 12:36:22.439161+08
78	4	e6564331036c35d2bd827a6395d21fc7e3144bfc5797e6f62e5bdb574350a219	$2y$10$LfBF94Vtce1IvWXusdsaFeQCV7aHSY7tehp/25tEEwvRQuV84/CTK	0	2026-11-07 13:25:56.902976+08	2026-11-07 13:21:52.265943+08	2026-11-07 13:20:56.902976+08
79	10	3d79e0e7e8226d81c1f22496881f3189ebd2ee32ea2ef3eaf1eba524b049788b	$2y$10$yv51Ot0DCiYJtV4FERRYbOB5CbSJwldovI887Q6pkGQcYXUcqKUR.	0	2026-11-07 13:30:40.151233+08	2026-11-07 13:26:01.913978+08	2026-11-07 13:25:40.151233+08
80	10	c875a15ae6d2b05aa9f53d2a19332c730a409c910f64a8e072bec6337841840d	$2y$10$.6TAuB0je/MWW715yHaIPOqCfuGpiMw1R5imZDVoO.KKvyDQdkS.m	0	2026-11-08 00:19:19.659261+08	2026-11-08 00:14:37.72134+08	2026-11-08 00:14:19.659261+08
81	10	8761f7a4568b52e3cc5050f87825390c07b9e8519635b135633de5ce51174c19	$2y$10$Cpvdx7iGFe5c2DGKZtNmmeF5r9JwuYbgAXNm2GyK1BtNO6lpUe/y6	0	2026-11-08 00:33:50.510571+08	2026-11-08 00:29:10.920457+08	2026-11-08 00:28:50.510571+08
82	4	0c8b642d0a084b4a2ee14a265fa7865308ca5031fd73956eac8827636b6fe1fb	$2y$10$2uyCOFZ0f6I7bJqeKvZFpeVSTHC1yZrg6fKJThcstb4ALojqcUDf.	0	2026-11-08 00:40:12.566431+08	2026-11-08 00:35:33.196298+08	2026-11-08 00:35:12.566431+08
83	4	ee349235f9f59ee3398e3dc4634804e71a499db8516a92fa721f9b041c9d924a	$2y$10$JPVK1NVfpSH0Ucc.tUtOPON/zXWpNFujuYve9yl.aYCQAFa9kueSy	0	2026-11-08 02:23:03.170998+08	2026-11-08 02:18:28.628582+08	2026-11-08 02:18:03.170998+08
84	4	6aa759362d7670aeb4caffb75297a3fb951cb40730c41915f86cf2e684ffaf7d	$2y$10$jKzxed8XWHe1Prr0I1/HPuQ7KFDF1p1p4YCyMM8ygGjFFg8S5DvBC	0	2026-11-08 02:35:51.571354+08	2026-11-08 02:31:13.212578+08	2026-11-08 02:30:51.571354+08
85	10	be7325f9a7a957a4818823051e63dfb1709ad7f4f4828bab713fc7d8666317bb	$2y$10$KgeCSGRL8XGU9WqQJf/LVuX8X1MrvzWNdvylsQ3uGnUK8Xlsytu0u	0	2026-11-08 02:52:46.253011+08	2026-11-08 02:48:01.754931+08	2026-11-08 02:47:46.253011+08
86	10	2308d47d3be1d7e07b9541bfab489a4ef50eec08dd77201e5d7606487786dde5	$2y$10$t0yBHV2eNOFJSDQoh7SSLuVBSrdrAtDGMDRK2GL49vPfIJ/FtBeBS	0	2026-11-08 08:31:35.182016+08	2026-11-08 08:27:10.601555+08	2026-11-08 08:26:35.182016+08
87	10	9916c8bd8fc4a4275817fa88bda22828c0565abe802ccecfff8aacb4a1454169	$2y$10$uzeZ0E.0aErFuPHCW.tR8.NACgSoPcAPnVp2nmZ1I4yAVnQNrhAnG	0	2026-11-08 09:05:28.533665+08	2026-11-08 09:01:12.924073+08	2026-11-08 09:00:28.533665+08
88	4	f5ae1dae375e3ca8bfcfb9dd6d2fe654d51f366fb562a8f9ee6252bde33b5a90	$2y$10$bmCbqS5F/lmWpw5MnkQ6..vvaItc1.kqEN3WgRzIA/vlI28Pg.o3C	0	2026-11-08 09:14:09.738225+08	2026-11-08 09:09:42.990647+08	2026-11-08 09:09:09.738225+08
89	4	e57c60f77be13ebb588aef3c1a017c10c8a52a12bc1b32f266ab1f967c737137	$2y$10$Dp2KePnPI0nhiuR9R4OzEutL7QOMG3e/9trHB9t3ckfVwxTuCg09y	0	2026-11-08 13:23:14.543774+08	2026-11-08 13:18:43.884654+08	2026-11-08 13:18:14.543774+08
90	4	d9ca79ed08761d635e0a0452b2040cb35599259f43f77c99fdd4152c8447a5bb	$2y$10$7N6LapRoFpoo4HCNxLS6xulGdJUK9P9Z8GZyuPYZybSHc7LAEjkYy	0	2026-11-13 14:54:48.61852+08	2026-11-13 14:50:15.517076+08	2026-11-13 14:49:48.61852+08
91	4	7b4b805e062aadf713fe05b7400579e915a45732936add98c5ff2a495cc8eeab	$2y$10$GchWUxJZvK/UnuI1KgBJKuAHok19rlXp5PyPH9BdPc5IjzfxNzVH.	0	2026-11-13 15:37:22.325629+08	2026-11-13 15:33:07.224439+08	2026-11-13 15:32:22.325629+08
92	4	3d2267b0311cfe1a1746c3d05e159dfdd8bc7a0aa18ad75aca05aa95c159e6ea	$2y$10$p6J4AjNnmH2gIi3P9Pf0Lu9sSzKw6dzMEIbcwboeG6/0z5yYRM.g.	0	2026-11-13 15:59:19.304591+08	2026-11-13 15:54:51.102999+08	2026-11-13 15:54:19.304591+08
93	4	fd4d42d0cb27be4b01ba736b2cada9608fe30586eaa94779bd2ddbc436506154	$2y$10$fsuTdU4iXm1sQww7qawbUelPo6W.QQvc2EP9bt/6x31cmLsTDor62	0	2026-11-14 14:22:00.038848+08	2026-11-14 14:46:26.506354+08	2026-11-14 14:17:00.038848+08
94	4	2d2f3653a1528950266887186cd159a02fc2f09be687407407bd047f0b156306	$2y$10$g3kK3d5ad9vu3fs4rhqZSeMljVE0uPxMB0.KyNida4ih5T1rw2t2u	0	2026-11-14 14:52:07.191522+08	2026-11-14 14:47:32.645839+08	2026-11-14 14:47:07.191522+08
95	10	4982d2eb0c484cd92cd698c2dbb0595af8e0eb4137458ab09581f720c5da7684	$2y$10$yKG5OZqIhdg7avcUt4fbI.3w1zXzd9NFXCS89x8Xr1/PXfOq1a3sa	0	2026-11-14 15:23:15.223233+08	2026-11-14 15:18:35.626345+08	2026-11-14 15:18:15.223233+08
96	4	0725745080495d83ff01513811dfb15f815607ae46f63dd061ecb6c892831d63	$2y$10$tsfl8LcvphGCi805wSQ9aOeUNJBcHJ/oKVuaigM9q3bTVXYXROfvC	0	2026-11-14 16:14:55.245811+08	2026-11-14 16:11:15.327176+08	2026-11-14 16:09:55.245811+08
97	4	0a33cf3aee6a21cd682bcc8cf14830bdb7dfdc47de8c09f49e378ac6b689de05	$2y$10$jYxET7jnahUzdldsOW4TXObcSOTO5agstbtJe2PpYNx/PJefzrNyy	0	2026-11-14 16:40:49.152864+08	2026-11-14 16:36:58.256986+08	2026-11-14 16:35:49.152864+08
98	4	06be99dd878a87601be00345787b20393391ed426961eedcc7f8dd9bef12ee60	$2y$10$8trT7RDBXLYwuAbiZbhOTuV7PHNRPm3GpyZRFDQDS8Qzn8L1mmeGi	0	2026-11-14 16:50:58.570799+08	2026-11-14 16:46:33.817445+08	2026-11-14 16:45:58.570799+08
99	10	7aed8833524146732c3778ec9dfdfe2355cf02fa10294ef17c03dd6f5fe7c797	$2y$10$FePPdVGSqQ4p/kg3wpi80.W34Hvxg2Qk.1czeIQps2VB6XzrBw9k2	0	2026-11-30 04:53:33.559492+08	2026-11-30 04:48:58.333068+08	2026-11-30 04:48:33.559492+08
100	4	a979af66e6808035b323070167769c73ee0f4291a03f534dade9c0d6178d4f53	$2y$10$hEQRTbjv7Hj.yg7aw2RN.uKxzyJ4JxSHDUH5bpCoC4RpCaFu9kJsu	0	2026-11-30 04:59:12.675743+08	2026-11-30 04:54:28.479348+08	2026-11-30 04:54:12.675743+08
101	4	77344c9a66690732c637c08354cdece5efadc8b040ae1887a52752732b94f1e9	$2y$10$GPKonBOITtIYxRAwLHIAW.MrzHA0hBnjIqqAdRQbNdklZF9VhxUhC	0	2026-11-30 05:26:05.186735+08	2026-11-30 05:21:28.592074+08	2026-11-30 05:21:05.186735+08
102	10	866b0d2d8168a695929e9768c44b08b298db9f1633c98d132ccd5b7c780edba1	$2y$10$CFbLwGHi/WJeP15UQzhXnOulFXv7dSS1PLeMt9VRZTlPWudr3fNmC	0	2026-11-30 05:31:24.368771+08	2026-11-30 05:26:47.229029+08	2026-11-30 05:26:24.368771+08
103	4	021068238d22ac33147171deed5f4656a5cc26054911d5e9c14d7a7d8294fbea	$2y$10$4C/a1jzwDVCTTw1kRJiKHukK1QIoXrPW8BfJ.yfuHOIKHcjhNy5T.	0	2026-11-30 05:41:25.808285+08	2026-11-30 05:36:47.569962+08	2026-11-30 05:36:25.808285+08
104	4	e4d8083a6641be7e933e08ce8ebe4a4cd443288bf971a5827830ee236bd4f2dc	$2y$10$kAD3yXNJ/l8EdFZd1tQ7DOrzHHA7qTqO6axkKj.QtEUIeot.svaoC	0	2026-11-30 18:08:01.061313+08	2026-11-30 18:04:04.703001+08	2026-11-30 18:03:01.061313+08
105	10	724f71f486f63cc8b3aa75d57401975b1eb74143358be59009d70eef92171214	$2y$10$PqDslPrnjIeC5ldmcSZk1eK9KU1buRiL/zo5CV.2XD.v/3kD63Z1q	0	2026-11-30 19:08:56.251538+08	2026-11-30 19:04:25.067325+08	2026-11-30 19:03:56.251538+08
106	10	c0cdb8acc14376d0e51d2b9dcf01114502f7a4acdf0ee81e64c1d4c0b83e4811	$2y$10$G1tJdu9nE6qDNy7Y4tu/4uJWICUfTy0.YglpQIU/jkrI0gf0g/4g2	0	2026-11-30 19:23:59.381213+08	2026-11-30 19:19:16.89849+08	2026-11-30 19:18:59.381213+08
107	10	5fdddd08053f03dbf74969640cf90907668609b8251c677a7e0fdbe43cd10a17	$2y$10$yyKBU3qIBFKZ6gezqA8WK.LSVy8goQB4QLwKmwtlb0bp5lmhkeADS	0	2026-11-30 19:43:11.220788+08	2026-11-30 19:38:31.622536+08	2026-11-30 19:38:11.220788+08
108	10	78b9c2dcce680be4e63b3c4b949d3653fe108d83a187acecaf8905d92f16de3b	$2y$10$oG0JhV3U4dPH.WmDheFIrOeE7O/A/Gdl/vCBwZuj/LxgI78yRMFCO	1	2026-11-30 20:05:41.677184+08	2026-11-30 20:01:18.299934+08	2026-11-30 20:00:41.677184+08
109	4	8aed19ea37abb5cb35b62d44852db0a0d6e2a756132b1cc9cdd7365c09b9fd6e	$2y$10$1Qex5W2CfAkq1TjShIT7uO/JBlq.F38iLqKlZWYfHqP0oPUfqUjpO	0	2026-11-30 21:24:02.190746+08	2026-11-30 21:19:28.739248+08	2026-11-30 21:19:02.190746+08
110	10	beb197b3b2d28affca7d8e24b3e27c880ab0b4fdacb29708eec7bd45a1ad5d4f	$2y$10$nGx7ZZlObTMe4uvHAp/bp.GLEhnWvW0/zQ6P5LJHZi4xKicZmCfwK	0	2026-12-01 02:39:19.575934+08	2026-12-01 02:34:23.292892+08	2026-12-01 02:34:19.575934+08
111	10	b2701c0ff5ea8a2d525415c366c1782531a4b49ee86ad5c883e9ce6bcc102920	$2y$10$6LEs8gu34P.DxUfHFeCzJOlnaHl7pelaaUqwQk.4bOXsPbTI1W79C	0	2026-12-01 02:39:53.626889+08	2026-12-01 02:34:56.680939+08	2026-12-01 02:34:53.626889+08
112	4	68f432f5e2f1ae5e8bfc7eca1ab79ab0d148b75bb6951578025d6bdeb0bee6e1	$2y$10$.xsaRV2HV6Pd00hsxOSZ/.FyINqA4WQDXgcBkDxQ0L0fuhSJlvbDi	0	2026-12-01 02:40:19.011013+08	2026-12-01 02:35:21.429538+08	2026-12-01 02:35:19.011013+08
113	10	551ad0f503fd8e10ae5e4a0ee10c0ea8a3012c16feb19c72e116ea9f575af92e	$2y$10$/Z3Ya5XpudGBAV1RP4m6IuyLZ3iIy2lGxmeLY7Ii3GGmikoWDfZeS	0	2026-12-01 02:51:13.804002+08	2026-12-01 02:46:16.333417+08	2026-12-01 02:46:13.804002+08
114	4	a594eba53b894913a9dff34c5bcb979aca1cf8a63ff14db7495b689df2589cd6	$2y$10$M/9sAeIkOgJi5YLrXtOB4uguSXWDuJZ2ryFrgQfyXEAiPLAcWmfGC	0	2026-12-01 02:51:57.408744+08	2026-12-01 02:46:59.915141+08	2026-12-01 02:46:57.408744+08
115	10	02fdb4221b116dabd918aae7d13abce959f37e33e095c83fedd96b34138e60ec	$2y$10$nBltKAYmAvgWWzAlNKGysOuFAHSO2FcRFASLZQcPh9pe96QGRz8Lq	0	2026-12-01 03:01:22.106989+08	2026-12-01 02:56:24.634457+08	2026-12-01 02:56:22.106989+08
116	4	13cb36eeef89c239a58a9b0612de372c2149cf6c969fe87c3927cc5969109933	$2y$10$9KQ.8.Mh8V.ew9umVGbPf.2FAgwLI6i/QL1jc99QRZFX0TUJiiiQe	0	2026-12-01 03:01:50.643316+08	2026-12-01 02:56:53.498469+08	2026-12-01 02:56:50.643316+08
117	10	5a17ce3f09454038801e33bbab7b00a4c4f6b52d8e2ee62da8fef8de2600fd7e	$2y$10$YDsSyb3L/szeSQ.pp5QxDeoqvMoK/Y1zQAHjqe.KxHlNNFmpRVBXu	0	2026-12-01 07:40:27.469577+08	2026-12-01 07:35:47.036483+08	2026-12-01 07:35:27.469577+08
118	4	df02b8ec8ec6f30706affe77c29f6ac7a05c8bd62f92419814972bf64d13eb88	$2y$10$B0mMQjs3Pa6e.1JX/MOSPeimFCBxg00VoR1h4wGNybTZGz8R0Pa2u	0	2026-12-01 07:44:12.422406+08	2026-12-01 07:39:59.80594+08	2026-12-01 07:39:12.422406+08
119	4	bed260266b03adb380bae11bd6516db86acce30543855490281a788cacfbb8a1	$2y$10$5TXZTZk8aYsxmBUDVKJQJOtxa2FHc6sNSkcW./UdDQHtVEKoRcEpG	0	2026-12-01 07:53:34.452696+08	2026-12-01 07:49:01.804835+08	2026-12-01 07:48:34.452696+08
120	10	bead0c9ad016402b1147c0dd1c70d649cb0160912ed905e54a03d3a0171ff683	$2y$10$WKcZySdNW5HIQ9QfTlGa3epGLhOMXFm3oSCwwkDAJvwOPqPEkdama	0	2026-12-01 08:15:22.063643+08	2026-12-01 08:10:55.413+08	2026-12-01 08:10:22.063643+08
122	10	3c9e4e32c160456ff6b3434ecbc188f7520bc4a81b8d6cb765c4b95049218378	$2y$10$eUW6TAf0uHR6qhX3qIUGwObma4TGojW3yUs6jixbpcWqw4YvhWiF2	0	2026-12-01 10:05:42.879661+08	2026-12-01 10:01:42.862942+08	2026-12-01 10:00:42.879661+08
121	10	4d61a3855cae1a73e224977d6492778d2cb8c1edbf62786b8395976ba877932b	$2y$10$MwmBRAETfLlZu1RMdfNjYu2PRqdBPg3aw3NHVZRsKKXMD/Yae82Fe	1	2026-12-01 09:16:50.218899+08	2026-12-01 09:12:21.723565+08	2026-12-01 09:11:50.218899+08
123	10	0c41f930f6f453dccf15fd332a0135e4aa3cf7bb51c87c7a90becd3e3564d3c2	$2y$10$2/ekR8Sd.FSaYqPEkjmIquWg8hav02kQwcLreMtWYGHbGZSzVgpqu	0	2026-12-01 10:12:42.654058+08	2026-12-01 10:08:22.812825+08	2026-12-01 10:07:42.654058+08
125	4	395f7d90d79c1a9d77a7ceaedccb5ab84178cb4625a80b0da970e475ecfc180e	$2y$10$eih6YV8F3srTEfOyJVz0H.55xvsM0LwZuqP3hoE.kV0/N/TB.Kd0u	0	2026-12-01 11:09:43.45849+08	2026-12-01 11:05:10.197272+08	2026-12-01 11:04:43.45849+08
124	10	fc937fc87510cfac6a5511b92b7dc674a6068460729af7a0b131e48b66bfe906	$2y$10$/5GbEi78TePWhmwOJOGoFeZfIInx8PwmJchiN1bGdqhB.j/pte4pG	0	2026-12-01 11:09:06.183683+08	2026-12-01 11:07:08.90478+08	2026-12-01 11:04:06.183683+08
126	10	612dc9d438990c53e0e5e5fd5664d7da79d9ebe254bf1c437f76b040ae6aa2db	$2y$10$6542eoBaHbuxc2/YReLFMeZGD28nQXsoJN22bFQ2r84sqFcM3kHVa	0	2026-12-01 11:12:08.90478+08	2026-12-01 11:07:26.225587+08	2026-12-01 11:07:08.90478+08
127	10	95a6333123f5c86114c996782abcde1a43683fd503a92afebf73e1a331502c89	$2y$10$TKWI4u7RLqwsSSj7YAJZVuhuh6lQaKxd/dmb1A27nPXkUTTLIUjSC	0	2026-12-01 11:42:33.597926+08	2026-12-01 11:38:00.894663+08	2026-12-01 11:37:33.597926+08
128	10	d1171d12fad162c8949fa356610ec484aee0745dc9a3ee15baf2d5ef369488b1	$2y$10$HE1WJ0XDT1MF1Z3bhtB3z.d7QWkwA7H590lD1XX5j2wZeB.jMr39O	0	2026-12-01 11:55:43.398781+08	2026-12-01 11:51:15.092913+08	2026-12-01 11:50:43.398781+08
129	10	b32555b532faf2b93d06ac6b4beee4abf92677fa7bd198da75be07b59b9b9db2	$2y$10$OPU/2v9TUvog1EXhy3mgNe52BYpXSDIW1XGd4eXgx74nDLep98fNC	0	2026-12-01 12:09:52.33308+08	2026-12-01 12:05:27.857932+08	2026-12-01 12:04:52.33308+08
130	4	91ebf7d1e56ce37765321bfee2b3e3c02606c6dfee4f86ce069e459b108b9a0f	$2y$10$JX9Wa2pgV0wzjSuLRHkcdOT7o.T6qMdbUplW/eGzLNOHOOQSc/2dq	0	2026-12-01 12:11:20.240449+08	2026-12-01 12:06:43.9817+08	2026-12-01 12:06:20.240449+08
131	10	5dbeda8abc4a3e9bc3e182741e806706da5352dbd37f3c3001349f2f5b232756	$2y$10$If4XBg52L9SbOrD/Oi91o.LbAX4hP7SHB8hBEkse2G4RyyhFa0SqW	0	2026-12-01 12:33:30.178678+08	2026-12-01 12:28:51.474081+08	2026-12-01 12:28:30.178678+08
132	4	fabd4a76fa3d8aa56ce82d8edfe3a379086c6fa97fbf3657a57b00c35f39ee9e	$2y$10$cchorvDEbpIOxZz2pTGsdOB73cE4vhuBsgkVNZq93WnebEOTbessu	0	2026-12-01 12:40:39.399751+08	2026-12-01 12:36:02.758591+08	2026-12-01 12:35:39.399751+08
133	10	fb182abceba9104c8a4a1aacb1554153c4b63e6b61f0378ec82f561d1ffa7fdb	$2y$10$E7j09GQ1.SuZbhnHJbO63.8G3vhTGGyEIf.5c0aUJuaK4W6DnvgbO	0	2026-12-01 12:43:15.416381+08	2026-12-01 12:38:30.065072+08	2026-12-01 12:38:15.416381+08
134	10	46250cf36deca68c9f4a03950fdac13164e39c41d462d9b4ac4459ceceb359ba	$2y$10$Kc/JlB.b1.7zK42CxmshNOPFQS89IhE2zFrnURn.QzLjzTV7WZNWi	0	2026-12-01 12:46:47.983094+08	2026-12-01 12:42:06.117332+08	2026-12-01 12:41:47.983094+08
135	10	db4272b5e2af7faa95c00cf7680cf949bd0976ed6dbed217c093b96460aa6614	$2y$10$q.e/Mj.ybZtOsDUbb2t7zOW4kZcZ0dUCvk/RhF3eyBYwUTU7CMGb2	0	2026-12-01 14:53:56.280075+08	2026-12-01 17:39:05.980986+08	2026-12-01 14:48:56.280075+08
136	10	360f20289486b8b455f98c0012d7c9ac706594646ba23c11fbc10af2cee2f8ce	$2y$10$QqVRnjW5hIhUG3uu1z1Puuwj7.gs/CNaqU8M28y/sVU.gjcxOq43S	0	2026-12-01 17:44:05.980986+08	2026-12-01 17:40:41.792049+08	2026-12-01 17:39:05.980986+08
137	10	3c84f9821a62e37d86c2de2a5209f5a40ae2f372ccc7503bd4f484c066ef1a5e	$2y$10$llvzAdL6MUoWkTulat50IefzbaDrm4m7yYoTA0OHMaZNjcti6/uz.	0	2026-12-01 18:30:14.823944+08	2026-12-01 18:25:56.511599+08	2026-12-01 18:25:14.823944+08
\.


--
-- TOC entry 5100 (class 0 OID 16485)
-- Dependencies: 228
-- Data for Name: onboarding_tasks; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.onboarding_tasks (id, employee_id, task, status, due_date, created_at) FROM stdin;
90	30	Medical Document	Completed	2026-12-22	2026-12-01 12:16:22.015668+08
91	30	Contract Signed	Completed	2026-12-06	2026-12-01 12:16:22.015668+08
92	30	Health Card	Completed	2026-12-31	2026-12-01 12:16:22.015668+08
93	30	NBI Document	Completed	2026-12-22	2026-12-01 12:16:22.015668+08
98	30	SSS Document Picture	Pending	2026-12-22	2026-12-01 12:47:34.870899+08
99	30	Pag-IBIG Document Picture	Pending	2026-12-22	2026-12-01 12:47:34.886427+08
94	30	PSA Picture	Completed	2026-12-22	2026-12-01 12:16:22.015668+08
95	30	Orientation & Company Policy Review	Completed	2026-12-15	2026-12-01 12:16:22.015668+08
96	30	Role-Specific Training	Completed	2026-12-29	2026-12-01 12:16:22.015668+08
97	30	Complete Required Initial Training	Completed	2026-12-22	2026-12-01 12:16:22.015668+08
\.


--
-- TOC entry 5102 (class 0 OID 16518)
-- Dependencies: 230
-- Data for Name: password_resets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.password_resets (id, user_id, otp_hash, reset_token_hash, expires_at, attempts, verified_at, used_at, created_at) FROM stdin;
41	10	$2y$10$S0WWA37S2appUoiM6mkebu0GivKaQDOkhBJMg5nG5MSQlLme3RBUy	\N	2026-12-01 07:39:58.068075+08	0	\N	\N	2026-12-01 07:34:58.068075+08
42	20	$2y$10$bUgSDrAlCe8m8SKV8x7kk.YlW48ew0tl/MwkTtoE0WxMxaWEGtKRm	0253efe220e0e0ef43b80917ec2c55fa8d1da8e0dafb8e8c960e40686593b627	2026-12-01 12:44:01.744794+08	0	2026-12-01 12:39:25.771187+08	2026-12-01 12:39:46.109676+08	2026-12-01 12:39:01.744794+08
\.


--
-- TOC entry 5108 (class 0 OID 16577)
-- Dependencies: 236
-- Data for Name: payslips; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payslips (id, user_id, employee_id, pay_period, pay_date, basic_salary, allowances, deductions, net_pay, status, created_at) FROM stdin;
\.


--
-- TOC entry 5114 (class 0 OID 24831)
-- Dependencies: 242
-- Data for Name: system_activities; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_activities (id, actor_id, actor_name, actor_role, activity, created_at) FROM stdin;
1	4	Admin User	admin	created a full-access Admin account for Admin	2026-10-05 16:37:46.812246+08
2	4	Admin User	admin	changed Admin User job title to Human Resources while retaining admin access	2026-10-05 16:37:46.812246+08
119	4	Human Resources	hr	logged in	2026-10-07 12:50:41.876496+08
122	7	Admin	admin	logged in	2026-10-07 19:47:19.409623+08
5	\N	Public user		reset their password	2026-10-05 16:49:06.320563+08
125	9	Human Resources	hr	logged in	2026-10-07 20:06:04.333639+08
128	10	Admin	admin	logged in	2026-10-07 20:12:28.7704+08
8	4	Human Resources	admin	updated the admin account name to Human Resources	2026-10-05 16:52:08.168697+08
131	13	Human Resources	hr	logged in	2026-10-07 21:02:08.142647+08
134	\N	Applicant	applicant	submitted an application	2026-10-07 21:35:22.306118+08
137	16	Admin	admin	scheduled an interview	2026-10-07 21:42:56.466603+08
140	19	Human Resources	hr	logged in	2026-10-07 21:55:26.609144+08
143	22	Human Resources	hr	logged in	2026-10-07 22:05:02.171377+08
146	24	Admin	admin	logged in	2026-10-08 01:06:51.856952+08
149	24	Admin	admin	updated an onboarding task	2026-10-08 01:32:18.860076+08
152	24	Admin	admin	updated an employee category	2026-10-08 01:33:39.610042+08
155	28	Admin	admin	logged in	2026-10-08 01:57:56.058375+08
158	29	Admin	admin	logged in	2026-10-08 02:23:45.705173+08
161	29	Admin	admin	updated an employee category	2026-10-08 02:26:31.878657+08
163	31	Admin	admin	logged in	2026-10-08 04:35:51.089571+08
165	33	Admin	admin	logged in	2026-10-08 04:46:13.857311+08
167	36	Admin	admin	logged in	2026-10-08 07:18:59.474662+08
169	\N	Applicant	applicant	submitted an application	2026-10-08 07:21:47.25331+08
170	\N	Admin		reset their password	2026-10-19 16:50:42.070586+08
172	40	Human Resources	hr	logged in	2026-10-19 16:52:17.640401+08
174	43	Human Resources	hr	logged in	2026-10-19 18:51:33.474375+08
176	45	Human Resources	hr	logged in	2026-10-27 13:03:50.790741+08
178	49	Human Resources	hr	logged in	2026-10-27 14:36:17.760565+08
180	51	Admin	admin	logged in	2026-10-27 15:42:35.2472+08
182	51	Admin	admin	scheduled an interview	2026-10-27 15:46:38.701268+08
183	53	Human Resources	hr	logged in	2026-11-07 05:26:40.73742+08
185	54	Admin	admin	logged in	2026-11-07 05:31:49.810995+08
33	4	Human Resources	admin	updated an onboarding task	2026-10-05 20:05:47.145643+08
34	4	Human Resources	admin	updated an onboarding task	2026-10-05 20:05:48.584243+08
35	4	Human Resources	admin	updated an onboarding task	2026-10-05 20:05:50.217675+08
187	56	Admin	admin	logged in	2026-11-07 05:58:32.003398+08
189	58	Human Resources	hr	logged in	2026-11-07 07:34:13.753771+08
191	60	Human Resources	hr	logged in	2026-11-07 08:08:35.352559+08
193	61	Human Resources	hr	logged in	2026-11-07 08:25:04.704245+08
195	63	Admin	admin	logged in	2026-11-07 08:33:48.622973+08
197	18	Nhes Nicole Priolo	employee	logged in	2026-11-07 08:35:35.191781+08
199	65	Admin	admin	logged in	2026-11-07 09:03:31.10363+08
201	67	Human Resources	hr	logged in	2026-11-07 09:05:39.337248+08
203	69	Admin	admin	logged in	2026-11-07 09:29:04.035704+08
205	71	Admin	admin	logged in	2026-11-07 09:39:28.192406+08
207	73	Admin	admin	logged in	2026-11-07 10:48:48.147561+08
209	75	Human Resources	hr	logged in	2026-11-07 11:24:21.15917+08
211	77	Admin	admin	logged in	2026-11-07 12:36:41.952404+08
213	76	Human Resources	hr	scheduled an interview	2026-11-07 12:39:55.969055+08
215	10	Admin	admin	deleted an employee record	2026-11-07 13:18:53.240869+08
217	10	Admin	admin	added an employee record	2026-11-07 13:19:18.713837+08
219	10	Admin	admin	deleted an employee record	2026-11-07 13:19:19.377297+08
53	10	Admin	admin	updated an employee category	2026-10-05 22:12:45.317812+08
54	10	Admin	admin	updated an employee category	2026-10-05 22:12:48.5788+08
55	10	Admin	admin	updated an employee category	2026-10-05 22:12:51.569796+08
221	79	Admin	admin	logged in	2026-11-07 13:26:02.02946+08
223	81	Admin	admin	logged in	2026-11-08 00:29:11.032926+08
58	10	Admin	admin	updated an employee category	2026-10-05 22:36:28.755431+08
225	83	Human Resources	hr	logged in	2026-11-08 02:18:28.743847+08
227	84	Human Resources	hr	logged in	2026-11-08 02:31:13.330872+08
229	84	Human Resources	hr	scheduled an interview	2026-11-08 02:33:12.271567+08
231	84	Human Resources	hr	scheduled an interview	2026-11-08 02:34:30.836821+08
233	19	Nhes Nvarro Priolo	employee	logged in	2026-11-08 02:36:53.04826+08
64	\N	Applicant	applicant	submitted an application	2026-10-06 00:02:32.441287+08
235	85	Admin	admin	logged in	2026-11-08 02:48:01.881342+08
237	19	Nhes Nvarro Priolo	employee	logged in	2026-11-08 08:49:46.289358+08
239	19	Nhes Nvarro Priolo	employee	clocked out	2026-11-08 08:51:28.358521+08
241	87	Admin	admin	logged in	2026-11-08 09:01:13.03652+08
69	4	Human Resources	admin	updated an applicant decision	2026-10-06 00:26:43.644583+08
70	\N	Applicant	applicant	submitted an application	2026-10-06 00:36:20.383887+08
71	4	Human Resources	admin	updated an applicant decision	2026-10-06 00:37:22.134317+08
72	4	Human Resources	admin	scheduled an interview	2026-10-06 00:39:59.067534+08
73	4	Human Resources	admin	updated an interview	2026-10-06 00:46:09.871504+08
243	19	Nhes Nvarro Priolo	employee	logged in	2026-11-08 09:07:04.309287+08
75	10	Admin	admin	updated an employee category	2026-10-06 00:57:18.072542+08
76	10	Admin	admin	updated an employee category	2026-10-06 00:57:38.502965+08
77	10	Admin	admin	updated an employee category	2026-10-06 00:57:40.370571+08
245	19	Nhes Nvarro Priolo	employee	logged in	2026-11-08 09:13:53.857024+08
247	89	Human Resources	hr	logged in	2026-11-08 13:18:44.019356+08
249	91	Human Resources	hr	logged in	2026-11-13 15:33:07.390418+08
251	94	Human Resources	hr	logged in	2026-11-14 14:47:32.775408+08
253	19	Nhes Nvarro Priolo	employee	logged in	2026-11-14 15:02:51.85675+08
255	96	Human Resources	hr	logged in	2026-11-14 16:11:15.433725+08
257	98	Human Resources	hr	logged in	2026-11-14 16:46:33.930818+08
258	\N	Admin		reset their password	2026-11-30 04:47:54.082289+08
260	\N	Admin		reset their password	2026-11-30 04:51:38.261107+08
262	\N	Admin		reset their password	2026-11-30 04:53:54.920251+08
264	101	Human Resources	hr	logged in	2026-11-30 05:21:28.727548+08
90	4	Human Resources	hr	updated an onboarding task	2026-10-07 09:21:35.874524+08
91	4	Human Resources	hr	updated an onboarding task	2026-10-07 09:21:38.93974+08
92	4	Human Resources	hr	updated an onboarding task	2026-10-07 09:21:40.849488+08
96	10	Admin	admin	published an announcement	2026-10-07 11:01:20.402591+08
98	\N	Applicant	applicant	submitted an application	2026-10-07 11:34:29.193154+08
101	4	Human Resources	hr	updated an applicant decision	2026-10-07 11:41:05.410792+08
102	\N	Applicant	applicant	submitted an application	2026-10-07 11:43:32.049541+08
105	4	Human Resources	hr	updated an applicant decision	2026-10-07 11:51:12.299782+08
106	4	Human Resources	hr	scheduled an interview	2026-10-07 11:51:56.128339+08
107	4	Human Resources	hr	updated an interview	2026-10-07 11:52:21.12112+08
108	4	Human Resources	hr	updated an onboarding task	2026-10-07 11:54:39.496092+08
120	5	Human Resources	hr	logged in	2026-10-07 12:56:53.327957+08
123	8	Human Resources	hr	logged in	2026-10-07 19:50:24.384631+08
126	9	Human Resources	hr	updated an applicant decision	2026-10-07 20:06:58.24432+08
129	11	Admin	admin	logged in	2026-10-07 20:55:37.808801+08
132	14	Human Resources	hr	logged in	2026-10-07 21:25:28.033426+08
135	16	Admin	admin	logged in	2026-10-07 21:36:13.507484+08
138	17	Admin	admin	logged in	2026-10-07 21:44:20.614042+08
141	20	Admin	admin	logged in	2026-10-07 21:56:26.327584+08
144	22	Human Resources	hr	updated an interview	2026-10-07 22:10:27.650196+08
147	24	Admin	admin	updated an onboarding task	2026-10-08 01:32:14.543786+08
3	4	Admin User	admin	logged in	2026-10-05 16:40:20.830691+08
4	4	Admin User	admin	logged in	2026-10-05 16:43:00.999188+08
6	10	Admin	admin	logged in	2026-10-05 16:49:15.258929+08
7	4	Admin User	admin	logged in	2026-10-05 16:50:24.722763+08
9	10	Admin	admin	logged in	2026-10-05 16:52:50.156941+08
10	4	Human Resources	admin	logged in	2026-10-05 16:55:22.502645+08
11	10	Admin	admin	logged in	2026-10-05 17:00:41.386191+08
12	10	Admin	admin	logged in	2026-10-05 17:14:18.521548+08
13	10	Admin	admin	logged in	2026-10-05 17:16:36.443151+08
14	4	Human Resources	admin	logged in	2026-10-05 17:22:04.53048+08
15	10	Admin	admin	logged in	2026-10-05 17:25:29.166901+08
16	10	Admin	admin	logged in	2026-10-05 17:47:42.757089+08
17	4	Human Resources	admin	logged in	2026-10-05 17:54:58.805126+08
18	10	Admin	admin	logged in	2026-10-05 17:55:25.419917+08
19	10	Admin	admin	logged in	2026-10-05 17:56:08.365111+08
20	4	Human Resources	admin	logged in	2026-10-05 17:56:33.244279+08
21	10	Admin	admin	logged in	2026-10-05 17:57:46.659722+08
22	4	Human Resources	admin	logged in	2026-10-05 18:00:26.895286+08
23	4	Human Resources	admin	logged in	2026-10-05 18:09:12.639521+08
24	4	Human Resources	admin	logged in	2026-10-05 18:19:03.177396+08
25	10	Admin	admin	logged in	2026-10-05 18:20:19.851014+08
26	10	Admin	admin	logged in	2026-10-05 18:36:53.974588+08
27	10	Admin	admin	logged in	2026-10-05 18:41:44.2537+08
28	10	Admin	admin	logged in	2026-10-05 19:26:44.567334+08
29	10	Admin	admin	logged in	2026-10-05 19:41:39.027242+08
30	4	Human Resources	admin	logged in	2026-10-05 19:46:13.312441+08
31	10	Admin	admin	logged in	2026-10-05 19:46:49.299168+08
32	4	Human Resources	admin	logged in	2026-10-05 20:01:27.32682+08
36	4	Human Resources	admin	logged in	2026-10-05 20:16:38.36638+08
37	10	Admin	admin	logged in	2026-10-05 20:20:43.292094+08
38	10	Admin	admin	logged in	2026-10-05 20:24:13.666231+08
39	10	Admin	admin	logged in	2026-10-05 20:33:40.76568+08
40	10	Admin	admin	logged in	2026-10-05 20:58:43.748599+08
41	10	Admin	admin	logged in	2026-10-05 21:04:13.695781+08
42	4	Human Resources	admin	logged in	2026-10-05 21:05:24.463083+08
43	4	Human Resources	admin	logged in	2026-10-05 21:09:32.954317+08
44	10	Admin	admin	logged in	2026-10-05 21:09:51.367235+08
45	4	Human Resources	admin	logged in	2026-10-05 21:10:39.044898+08
46	10	Admin	admin	logged in	2026-10-05 21:21:33.763081+08
47	10	Admin	admin	logged in	2026-10-05 21:24:55.257604+08
48	4	Human Resources	admin	logged in	2026-10-05 21:25:14.393211+08
49	10	Admin	admin	logged in	2026-10-05 21:28:53.36248+08
50	10	Admin	admin	logged in	2026-10-05 21:42:04.973567+08
51	10	Admin	admin	logged in	2026-10-05 21:54:29.548393+08
52	10	Admin	admin	logged in	2026-10-05 22:07:14.982411+08
56	10	Admin	admin	logged in	2026-10-05 22:17:46.748855+08
57	10	Admin	admin	logged in	2026-10-05 22:35:09.158587+08
59	4	Human Resources	admin	logged in	2026-10-05 22:37:19.888716+08
60	4	Human Resources	admin	logged in	2026-10-05 23:28:35.86732+08
61	10	Admin	admin	logged in	2026-10-05 23:29:46.346561+08
62	4	Human Resources	admin	logged in	2026-10-05 23:40:05.414476+08
63	4	Human Resources	admin	logged in	2026-10-05 23:58:59.500179+08
65	10	Admin	admin	logged in	2026-10-06 00:08:38.453223+08
66	4	Human Resources	admin	logged in	2026-10-06 00:09:27.49041+08
67	10	Admin	admin	logged in	2026-10-06 00:13:24.320658+08
68	4	Human Resources	admin	logged in	2026-10-06 00:16:42.325115+08
74	10	Admin	admin	logged in	2026-10-06 00:53:57.868163+08
78	4	Human Resources	hr	logged in	2026-10-06 01:14:18.776976+08
79	4	Human Resources	hr	logged in	2026-10-06 01:16:29.495735+08
80	4	Human Resources	hr	logged in	2026-10-06 01:20:33.789225+08
81	10	Admin	admin	logged in	2026-10-06 01:30:55.590341+08
82	10	Admin	admin	logged in	2026-10-06 01:39:01.763993+08
83	10	Admin	admin	logged in	2026-10-06 01:47:54.081934+08
84	10	Admin	admin	logged in	2026-10-06 02:06:47.560482+08
85	4	Human Resources	hr	logged in	2026-10-07 08:03:21.310143+08
86	10	Admin	admin	logged in	2026-10-07 08:16:59.369168+08
87	4	Human Resources	hr	logged in	2026-10-07 08:23:31.441555+08
88	10	Admin	admin	logged in	2026-10-07 08:46:30.484907+08
89	4	Human Resources	hr	logged in	2026-10-07 09:20:38.271838+08
93	4	Human Resources	hr	logged in	2026-10-07 10:35:07.016796+08
94	4	Human Resources	hr	logged in	2026-10-07 10:40:59.785368+08
95	10	Admin	admin	logged in	2026-10-07 10:52:47.927036+08
97	4	Human Resources	hr	logged in	2026-10-07 11:01:46.394928+08
99	4	Human Resources	hr	logged in	2026-10-07 11:34:43.307808+08
100	4	Human Resources	hr	logged in	2026-10-07 11:39:11.892782+08
103	4	Human Resources	hr	logged in	2026-10-07 11:45:15.659786+08
104	4	Human Resources	hr	logged in	2026-10-07 11:50:41.34357+08
150	24	Admin	admin	updated an employee category	2026-10-08 01:33:27.609932+08
153	26	Human Resources	hr	logged in	2026-10-08 01:44:30.266027+08
156	28	Admin	admin	updated an employee category	2026-10-08 01:58:03.792839+08
159	30	Human Resources	hr	logged in	2026-10-08 02:24:56.845571+08
109	4	Human Resources	hr	logged in	2026-10-07 12:04:15.2028+08
110	10	Admin	admin	logged in	2026-10-07 12:13:34.884101+08
111	4	Human Resources	hr	logged in	2026-10-07 12:15:05.135114+08
112	10	Admin	admin	logged in	2026-10-07 12:17:07.362246+08
113	4	Human Resources	hr	logged in	2026-10-07 12:18:07.794742+08
114	4	Human Resources	hr	logged in	2026-10-07 12:31:28.760312+08
115	10	Admin	admin	logged in	2026-10-07 12:34:21.833908+08
121	6	Human Resources	hr	logged in	2026-10-07 13:01:15.018058+08
124	\N	Applicant	applicant	submitted an application	2026-10-07 20:00:04.637582+08
127	9	Human Resources	hr	scheduled an interview	2026-10-07 20:08:46.482832+08
130	12	Human Resources	hr	logged in	2026-10-07 20:56:41.805039+08
133	15	Human Resources	hr	logged in	2026-10-07 21:26:32.004109+08
136	16	Admin	admin	updated an applicant decision	2026-10-07 21:42:07.207141+08
139	18	Human Resources	hr	logged in	2026-10-07 21:53:50.018248+08
142	21	Human Resources	hr	logged in	2026-10-07 21:58:16.496387+08
145	23	Human Resources	hr	logged in	2026-10-08 01:00:10.424318+08
148	24	Admin	admin	updated an onboarding task	2026-10-08 01:32:17.277625+08
151	24	Admin	admin	updated an employee category	2026-10-08 01:33:33.284672+08
154	27	Admin	admin	logged in	2026-10-08 01:46:54.261172+08
157	28	Admin	admin	updated an employee category	2026-10-08 02:18:10.945652+08
160	29	Admin	admin	updated an employee category	2026-10-08 02:26:26.598917+08
162	29	Admin	admin	updated an employee category	2026-10-08 02:28:01.561102+08
164	32	Human Resources	hr	logged in	2026-10-08 04:37:35.843964+08
166	34	Admin	admin	logged in	2026-10-08 05:23:42.618226+08
168	37	Human Resources	hr	logged in	2026-10-08 07:20:02.051734+08
171	39	Admin	admin	logged in	2026-10-19 16:51:14.142375+08
173	41	Human Resources	hr	logged in	2026-10-19 17:26:36.095611+08
175	44	Admin	admin	logged in	2026-10-27 13:02:34.08257+08
177	46	Human Resources	hr	logged in	2026-10-27 13:28:10.40156+08
179	50	Human Resources	hr	logged in	2026-10-27 15:36:36.179937+08
181	51	Admin	admin	updated an applicant decision	2026-10-27 15:44:18.552697+08
184	\N	Admin		reset their password	2026-11-07 05:31:12.331132+08
186	55	Human Resources	hr	logged in	2026-11-07 05:37:16.909245+08
188	57	Admin	admin	logged in	2026-11-07 06:08:52.627919+08
190	59	Human Resources	hr	logged in	2026-11-07 07:44:51.059792+08
192	60	Human Resources	hr	updated an interview	2026-11-07 08:08:50.38963+08
194	62	Human Resources	hr	logged in	2026-11-07 08:25:40.479866+08
196	63	Admin	admin	updated a user account	2026-11-07 08:35:19.004259+08
198	\N	Admin		reset their password	2026-11-07 09:03:01.757025+08
200	66	Human Resources	hr	logged in	2026-11-07 09:04:49.885365+08
202	68	Human Resources	hr	logged in	2026-11-07 09:16:50.563502+08
204	70	Human Resources	hr	logged in	2026-11-07 09:38:42.776541+08
206	72	Admin	admin	logged in	2026-11-07 09:46:47.513955+08
208	74	Human Resources	hr	logged in	2026-11-07 10:50:29.987917+08
210	76	Human Resources	hr	logged in	2026-11-07 12:35:35.518504+08
212	76	Human Resources	hr	updated an interview	2026-11-07 12:39:14.76714+08
214	10	Admin	admin	added an employee record	2026-11-07 13:18:52.598508+08
216	10	Admin	admin	added an employee record	2026-11-07 13:19:18.619639+08
218	10	Admin	admin	deleted an employee record	2026-11-07 13:19:19.082297+08
220	78	Human Resources	hr	logged in	2026-11-07 13:21:52.383017+08
222	80	Admin	admin	logged in	2026-11-08 00:14:37.841782+08
224	82	Human Resources	hr	logged in	2026-11-08 00:35:33.307563+08
226	\N	Applicant	applicant	submitted an application	2026-11-08 02:30:38.151906+08
228	84	Human Resources	hr	updated an applicant decision	2026-11-08 02:32:15.252919+08
230	84	Human Resources	hr	updated an interview	2026-11-08 02:33:53.02197+08
232	84	Human Resources	hr	updated an interview	2026-11-08 02:35:04.738253+08
234	19	Nhes Nvarro Priolo	employee	changed their password	2026-11-08 02:37:36.741012+08
236	86	Admin	admin	logged in	2026-11-08 08:27:10.715572+08
238	19	Nhes Nvarro Priolo	employee	clocked in	2026-11-08 08:51:24.513118+08
240	19	Nhes Nvarro Priolo	employee	logged in	2026-11-08 08:59:49.918479+08
242	19	Nhes Nvarro Priolo	employee	logged in	2026-11-08 09:01:45.616736+08
244	88	Human Resources	hr	logged in	2026-11-08 09:09:43.11201+08
246	19	Nhes Nvarro Priolo	employee	logged in	2026-11-08 13:10:07.739336+08
248	90	Human Resources	hr	logged in	2026-11-13 14:50:15.678824+08
250	92	Human Resources	hr	logged in	2026-11-13 15:54:51.281295+08
252	\N	Admin		reset their password	2026-11-14 15:02:42.736391+08
254	95	Admin	admin	logged in	2026-11-14 15:18:35.756757+08
256	97	Human Resources	hr	logged in	2026-11-14 16:36:58.366898+08
259	99	Admin	admin	logged in	2026-11-30 04:48:58.462912+08
261	19	Nhes Nvarro Priolo	employee	logged in	2026-11-30 04:51:56.428197+08
263	100	Human Resources	hr	logged in	2026-11-30 04:54:28.598357+08
265	102	Admin	admin	logged in	2026-11-30 05:26:47.551279+08
266	103	Human Resources	hr	logged in	2026-11-30 05:36:47.687267+08
267	104	Human Resources	hr	logged in	2026-11-30 18:04:04.817772+08
268	105	Admin	admin	logged in	2026-11-30 19:04:25.191469+08
269	105	Admin	admin	updated an employee category	2026-11-30 19:07:03.233373+08
270	106	Admin	admin	logged in	2026-11-30 19:19:17.024664+08
271	107	Admin	admin	logged in	2026-11-30 19:38:31.738586+08
272	108	Admin	admin	logged in	2026-11-30 20:01:18.548905+08
273	109	Human Resources	hr	logged in	2026-11-30 21:19:28.847171+08
274	117	Admin	admin	logged in	2026-12-01 07:35:47.166453+08
275	118	Human Resources	hr	logged in	2026-12-01 07:39:59.922977+08
276	119	Human Resources	hr	logged in	2026-12-01 07:49:01.9203+08
277	120	Admin	admin	logged in	2026-12-01 08:10:55.528798+08
278	121	Admin	admin	logged in	2026-12-01 09:12:21.837235+08
279	122	Admin	admin	logged in	2026-12-01 10:01:42.991869+08
280	123	Admin	admin	logged in	2026-12-01 10:08:22.940704+08
281	123	Admin	admin	updated job website settings	2026-12-01 10:08:54.193491+08
282	123	Admin	admin	updated job website settings	2026-12-01 10:09:20.334465+08
283	123	Admin	admin	updated job website settings	2026-12-01 10:09:34.649847+08
284	125	Human Resources	hr	logged in	2026-12-01 11:05:10.328419+08
285	126	Admin	admin	logged in	2026-12-01 11:07:26.352686+08
286	127	Admin	admin	logged in	2026-12-01 11:38:01.010904+08
287	128	Admin	admin	logged in	2026-12-01 11:51:15.210125+08
288	\N	Applicant	applicant	submitted an application	2026-12-01 12:04:35.908686+08
289	129	Admin	admin	logged in	2026-12-01 12:05:27.96519+08
290	130	Human Resources	hr	logged in	2026-12-01 12:06:44.08967+08
291	130	Human Resources	hr	updated an applicant decision	2026-12-01 12:07:05.908441+08
292	130	Human Resources	hr	scheduled an interview	2026-12-01 12:07:50.419445+08
293	130	Human Resources	hr	updated an interview	2026-12-01 12:09:03.940691+08
294	130	Human Resources	hr	scheduled an interview	2026-12-01 12:15:23.517419+08
295	130	Human Resources	hr	updated an interview	2026-12-01 12:16:22.312003+08
296	131	Admin	admin	logged in	2026-12-01 12:28:51.653724+08
297	131	Admin	admin	updated an employee category	2026-12-01 12:28:58.771938+08
298	132	Human Resources	hr	logged in	2026-12-01 12:36:02.867474+08
299	132	Human Resources	hr	updated an onboarding task	2026-12-01 12:37:54.106467+08
300	132	Human Resources	hr	updated an onboarding task	2026-12-01 12:37:55.560472+08
301	133	Admin	admin	logged in	2026-12-01 12:38:30.191792+08
302	\N	Admin		reset their password	2026-12-01 12:39:46.212391+08
303	20	Pash Nash Tash	employee	logged in	2026-12-01 12:39:57.578612+08
304	134	Admin	admin	logged in	2026-12-01 12:42:06.24513+08
305	134	Admin	admin	updated an onboarding task	2026-12-01 12:42:14.838302+08
306	134	Admin	admin	updated an onboarding task	2026-12-01 12:42:16.669968+08
307	134	Admin	admin	updated an onboarding task	2026-12-01 12:42:17.995039+08
308	134	Admin	admin	updated an employee category	2026-12-01 12:45:11.620406+08
309	136	Admin	admin	logged in	2026-12-01 17:40:42.036057+08
310	137	Admin	admin	logged in	2026-12-01 18:25:56.699612+08
\.


--
-- TOC entry 5119 (class 0 OID 33100)
-- Dependencies: 247
-- Data for Name: temp_removed_employee_users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.temp_removed_employee_users (id, email, password, role, name, "position", department, employee_id, created_at) FROM stdin;
\.


--
-- TOC entry 5117 (class 0 OID 33092)
-- Dependencies: 245
-- Data for Name: temp_removed_employees; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.temp_removed_employees (id, employee_id, name, email, department, role, status, phone, address, date_of_birth, gender, emergency_contact, age, place_of_birth, tin, civil_status, last_name, first_name, middle_name, created_at, bank_name, bank_account, sss_number, pag_ibig_number, nbi_number, emergency_contact_name, emergency_contact_phone, id_photo_path, id_picture_path, resume_path, sss_photo_path, pag_ibig_photo_path, nbi_photo_path, health_card_photo_path, psa_photo_path, applied_date, archived_at, archived_by, comments, certificate_received_at, contract_signed_photo_path) FROM stdin;
\.


--
-- TOC entry 5118 (class 0 OID 33097)
-- Dependencies: 246
-- Data for Name: temp_removed_onboarding_tasks; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.temp_removed_onboarding_tasks (id, employee_id, task, status, due_date, created_at) FROM stdin;
\.


--
-- TOC entry 5090 (class 0 OID 16389)
-- Dependencies: 218
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, email, password, role, name, "position", department, employee_id, created_at) FROM stdin;
10	priolonhes447@gmail.com	$2y$10$/EdwySteYyNUvsVTLweYcuJf4J.ieA3BcMxY86RNhkdV3t/ftX4GG	admin	Admin	HR Manager	Human Resources	ADMIN002	2026-11-07 08:59:03.888271+08
4	phnhes@gmail.com	$2y$10$fEZKACV5agNw/FYXhZl6T.RNDakYpK1MPgYKkq9fcGk35noHuK9tG	hr	Human Resources	Human Resources	Human Resources	ADMIN001	2026-11-07 08:59:03.897844+08
20	nheston42@gmail.com	$2y$10$mbBrmuFet9T7oOXU.zFOmOpbURs8GSbtcTSZykjlkJ196dSGnwKHm	employee	Pash Nash Tash	Driver	HR	EMP001	2026-12-01 12:16:22.015668+08
\.


--
-- TOC entry 5141 (class 0 OID 0)
-- Dependencies: 225
-- Name: announcement_reads_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.announcement_reads_id_seq', 1, false);


--
-- TOC entry 5142 (class 0 OID 0)
-- Dependencies: 223
-- Name: announcements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.announcements_id_seq', 4, true);


--
-- TOC entry 5143 (class 0 OID 0)
-- Dependencies: 221
-- Name: applicants_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.applicants_id_seq', 24, true);


--
-- TOC entry 5144 (class 0 OID 0)
-- Dependencies: 233
-- Name: attendance_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.attendance_id_seq', 2, true);


--
-- TOC entry 5145 (class 0 OID 0)
-- Dependencies: 237
-- Name: employee_documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.employee_documents_id_seq', 1, false);


--
-- TOC entry 5146 (class 0 OID 0)
-- Dependencies: 219
-- Name: employees_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.employees_id_seq', 30, true);


--
-- TOC entry 5147 (class 0 OID 0)
-- Dependencies: 239
-- Name: interviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.interviews_id_seq', 14, true);


--
-- TOC entry 5148 (class 0 OID 0)
-- Dependencies: 231
-- Name: leave_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.leave_requests_id_seq', 1, false);


--
-- TOC entry 5149 (class 0 OID 0)
-- Dependencies: 243
-- Name: login_verifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.login_verifications_id_seq', 137, true);


--
-- TOC entry 5150 (class 0 OID 0)
-- Dependencies: 227
-- Name: onboarding_tasks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.onboarding_tasks_id_seq', 99, true);


--
-- TOC entry 5151 (class 0 OID 0)
-- Dependencies: 229
-- Name: password_resets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.password_resets_id_seq', 42, true);


--
-- TOC entry 5152 (class 0 OID 0)
-- Dependencies: 235
-- Name: payslips_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.payslips_id_seq', 1, false);


--
-- TOC entry 5153 (class 0 OID 0)
-- Dependencies: 241
-- Name: system_activities_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.system_activities_id_seq', 310, true);


--
-- TOC entry 5154 (class 0 OID 0)
-- Dependencies: 217
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 20, true);


--
-- TOC entry 4898 (class 2606 OID 16471)
-- Name: announcement_reads announcement_reads_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT announcement_reads_pkey PRIMARY KEY (id);


--
-- TOC entry 4896 (class 2606 OID 16463)
-- Name: announcements announcements_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_pkey PRIMARY KEY (id);


--
-- TOC entry 4894 (class 2606 OID 16452)
-- Name: applicants applicants_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.applicants
    ADD CONSTRAINT applicants_pkey PRIMARY KEY (id);


--
-- TOC entry 4909 (class 2606 OID 16570)
-- Name: attendance attendance_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT attendance_pkey PRIMARY KEY (id);


--
-- TOC entry 4913 (class 2606 OID 16608)
-- Name: employee_documents employee_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_documents
    ADD CONSTRAINT employee_documents_pkey PRIMARY KEY (id);


--
-- TOC entry 4887 (class 2606 OID 16435)
-- Name: employees employees_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_email_key UNIQUE (email);


--
-- TOC entry 4889 (class 2606 OID 16433)
-- Name: employees employees_employee_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_employee_id_key UNIQUE (employee_id);


--
-- TOC entry 4892 (class 2606 OID 16431)
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (id);


--
-- TOC entry 4915 (class 2606 OID 16636)
-- Name: interviews interviews_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.interviews
    ADD CONSTRAINT interviews_pkey PRIMARY KEY (id);


--
-- TOC entry 4925 (class 2606 OID 33125)
-- Name: job_postings job_postings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.job_postings
    ADD CONSTRAINT job_postings_pkey PRIMARY KEY (id);


--
-- TOC entry 4927 (class 2606 OID 33144)
-- Name: job_website_settings job_website_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.job_website_settings
    ADD CONSTRAINT job_website_settings_pkey PRIMARY KEY (id);


--
-- TOC entry 4907 (class 2606 OID 16550)
-- Name: leave_requests leave_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_requests
    ADD CONSTRAINT leave_requests_pkey PRIMARY KEY (id);


--
-- TOC entry 4920 (class 2606 OID 24882)
-- Name: login_verifications login_verifications_challenge_hash_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.login_verifications
    ADD CONSTRAINT login_verifications_challenge_hash_key UNIQUE (challenge_hash);


--
-- TOC entry 4922 (class 2606 OID 24880)
-- Name: login_verifications login_verifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.login_verifications
    ADD CONSTRAINT login_verifications_pkey PRIMARY KEY (id);


--
-- TOC entry 4902 (class 2606 OID 16494)
-- Name: onboarding_tasks onboarding_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.onboarding_tasks
    ADD CONSTRAINT onboarding_tasks_pkey PRIMARY KEY (id);


--
-- TOC entry 4904 (class 2606 OID 16529)
-- Name: password_resets password_resets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_resets
    ADD CONSTRAINT password_resets_pkey PRIMARY KEY (id);


--
-- TOC entry 4911 (class 2606 OID 16589)
-- Name: payslips payslips_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payslips
    ADD CONSTRAINT payslips_pkey PRIMARY KEY (id);


--
-- TOC entry 4918 (class 2606 OID 24838)
-- Name: system_activities system_activities_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_activities
    ADD CONSTRAINT system_activities_pkey PRIMARY KEY (id);


--
-- TOC entry 4900 (class 2606 OID 16473)
-- Name: announcement_reads unique_user_announcement; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT unique_user_announcement UNIQUE (user_id, announcement_id);


--
-- TOC entry 4879 (class 2606 OID 16403)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 4881 (class 2606 OID 16405)
-- Name: users users_employee_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_employee_id_key UNIQUE (employee_id);


--
-- TOC entry 4884 (class 2606 OID 16401)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4885 (class 1259 OID 24840)
-- Name: employees_archived_at_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX employees_archived_at_idx ON public.employees USING btree (archived_at, id DESC) WHERE (archived_at IS NOT NULL);


--
-- TOC entry 4890 (class 1259 OID 33105)
-- Name: employees_normalized_name_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX employees_normalized_name_idx ON public.employees USING btree (lower(regexp_replace(btrim((name)::text), '[[:space:]]+'::text, ' '::text, 'g'::text)));


--
-- TOC entry 4923 (class 1259 OID 24888)
-- Name: login_verifications_user_created_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX login_verifications_user_created_idx ON public.login_verifications USING btree (user_id, created_at DESC);


--
-- TOC entry 4905 (class 1259 OID 16535)
-- Name: password_resets_user_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX password_resets_user_idx ON public.password_resets USING btree (user_id, created_at DESC);


--
-- TOC entry 4916 (class 1259 OID 24839)
-- Name: system_activities_created_at_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX system_activities_created_at_idx ON public.system_activities USING btree (created_at DESC, id DESC);


--
-- TOC entry 4882 (class 1259 OID 33106)
-- Name: users_normalized_name_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX users_normalized_name_idx ON public.users USING btree (lower(regexp_replace(btrim((name)::text), '[[:space:]]+'::text, ' '::text, 'g'::text)));


--
-- TOC entry 4942 (class 2620 OID 24850)
-- Name: applicants applicants_unique_person_name_insert; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER applicants_unique_person_name_insert BEFORE INSERT ON public.applicants FOR EACH ROW EXECUTE FUNCTION public.enforce_unique_person_name();


--
-- TOC entry 4943 (class 2620 OID 24851)
-- Name: applicants applicants_unique_person_name_update; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER applicants_unique_person_name_update BEFORE UPDATE OF name, email, status ON public.applicants FOR EACH ROW EXECUTE FUNCTION public.enforce_unique_person_name();


--
-- TOC entry 4940 (class 2620 OID 24848)
-- Name: employees employees_unique_person_name_insert; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER employees_unique_person_name_insert BEFORE INSERT ON public.employees FOR EACH ROW EXECUTE FUNCTION public.enforce_unique_person_name();


--
-- TOC entry 4941 (class 2620 OID 24849)
-- Name: employees employees_unique_person_name_update; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER employees_unique_person_name_update BEFORE UPDATE OF name, email ON public.employees FOR EACH ROW EXECUTE FUNCTION public.enforce_unique_person_name();


--
-- TOC entry 4938 (class 2620 OID 33107)
-- Name: users users_unique_person_name_insert; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER users_unique_person_name_insert BEFORE INSERT ON public.users FOR EACH ROW EXECUTE FUNCTION public.enforce_unique_person_name();


--
-- TOC entry 4939 (class 2620 OID 33108)
-- Name: users users_unique_person_name_update; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER users_unique_person_name_update BEFORE UPDATE OF name ON public.users FOR EACH ROW EXECUTE FUNCTION public.enforce_unique_person_name();


--
-- TOC entry 4928 (class 2606 OID 16479)
-- Name: announcement_reads announcement_reads_announcement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT announcement_reads_announcement_id_fkey FOREIGN KEY (announcement_id) REFERENCES public.announcements(id) ON DELETE CASCADE;


--
-- TOC entry 4929 (class 2606 OID 16474)
-- Name: announcement_reads announcement_reads_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT announcement_reads_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 4933 (class 2606 OID 16571)
-- Name: attendance attendance_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT attendance_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 4935 (class 2606 OID 16609)
-- Name: employee_documents employee_documents_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_documents
    ADD CONSTRAINT employee_documents_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 4936 (class 2606 OID 16637)
-- Name: interviews interviews_applicant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.interviews
    ADD CONSTRAINT interviews_applicant_id_fkey FOREIGN KEY (applicant_id) REFERENCES public.applicants(id) ON DELETE CASCADE;


--
-- TOC entry 4932 (class 2606 OID 16551)
-- Name: leave_requests leave_requests_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_requests
    ADD CONSTRAINT leave_requests_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 4937 (class 2606 OID 24883)
-- Name: login_verifications login_verifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.login_verifications
    ADD CONSTRAINT login_verifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 4930 (class 2606 OID 16495)
-- Name: onboarding_tasks onboarding_tasks_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.onboarding_tasks
    ADD CONSTRAINT onboarding_tasks_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE CASCADE;


--
-- TOC entry 4931 (class 2606 OID 16530)
-- Name: password_resets password_resets_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_resets
    ADD CONSTRAINT password_resets_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 4934 (class 2606 OID 16590)
-- Name: payslips payslips_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payslips
    ADD CONSTRAINT payslips_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


-- Completed on 2026-12-06 20:28:14

--
-- PostgreSQL database dump complete
--

\unrestrict WaffCqYqsr0daJcEmioxCnHdjZ8bZlGyNRvzHXiriy5EG1CicM5hxnnzdWbDKW4


--
-- PostgreSQL database dump
--

\restrict 97x5eeNNUBLN6UPZaT9n6U7eEFfZcEDLrs0adDbI50tn5ZYYlNZ9dbLCxwjO9X2

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alerts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alerts (
    id character varying(36) NOT NULL,
    dedupe_key character varying(120),
    staff_id character varying(36),
    ward_id character varying(36),
    alert_type character varying(30) NOT NULL,
    severity character varying(10) NOT NULL,
    message character varying(500) NOT NULL,
    message_mr character varying(500),
    details_json text,
    is_resolved smallint DEFAULT 0 NOT NULL,
    triggered_at timestamp without time zone NOT NULL,
    resolved_at timestamp without time zone,
    resolved_by_id character varying(36),
    resolution_note character varying(500),
    CONSTRAINT ck_alerts_is_resolved CHECK ((is_resolved = ANY (ARRAY[0, 1]))),
    CONSTRAINT ck_alerts_resolved_at CHECK (((is_resolved = 0) OR (resolved_at IS NOT NULL))),
    CONSTRAINT ck_alerts_severity CHECK (((severity)::text = ANY ((ARRAY['LOW'::character varying, 'MEDIUM'::character varying, 'HIGH'::character varying, 'CRITICAL'::character varying])::text[]))),
    CONSTRAINT ck_alerts_type CHECK (((alert_type)::text = ANY ((ARRAY['LATE_CHECKIN'::character varying, 'OUT_OF_ZONE'::character varying, 'MISSED_SPOT_CHECK'::character varying, 'GHOST_PUNCH'::character varying, 'ABSENT'::character varying, 'TAMPER_DETECTED'::character varying, 'STATIONARY_TOO_LONG'::character varying, 'TASK_OVERDUE'::character varying, 'REPEATED_LATE'::character varying, 'NOT_CHECKED_IN'::character varying])::text[])))
);


--
-- Name: attendance_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.attendance_logs (
    id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    attendance_date date NOT NULL,
    ward_id character varying(36),
    office_id character varying(36),
    assignment_id character varying(36),
    shift_type character varying(20),
    status character varying(20) DEFAULT 'ABSENT'::character varying NOT NULL,
    is_late smallint DEFAULT 0 NOT NULL,
    late_minutes integer DEFAULT 0 NOT NULL,
    worked_minutes integer,
    checkin_client_uuid character varying(36),
    checkin_at timestamp without time zone,
    checkin_lat numeric(10,7),
    checkin_lng numeric(10,7),
    checkin_accuracy_m numeric(8,2),
    checkin_in_geofence smallint DEFAULT 0 NOT NULL,
    checkin_distance_m numeric(8,2),
    checkin_is_mocked smallint DEFAULT 0 NOT NULL,
    checkin_challenge_id character varying(36),
    checkin_face_score numeric(5,4),
    checkin_face_passed smallint DEFAULT 0 NOT NULL,
    checkin_mode character varying(20),
    checkin_marked_by_id character varying(36),
    checkout_client_uuid character varying(36),
    checkout_at timestamp without time zone,
    checkout_lat numeric(10,7),
    checkout_lng numeric(10,7),
    checkout_accuracy_m numeric(8,2),
    checkout_in_geofence smallint,
    checkout_type character varying(30),
    checkout_mode character varying(20),
    checkout_marked_by_id character varying(36),
    is_suspicious smallint DEFAULT 0 NOT NULL,
    notes character varying(500),
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_attendance_bools CHECK (((is_late = ANY (ARRAY[0, 1])) AND (is_suspicious = ANY (ARRAY[0, 1])))),
    CONSTRAINT ck_attendance_checkin_bools CHECK (((checkin_in_geofence = ANY (ARRAY[0, 1])) AND (checkin_is_mocked = ANY (ARRAY[0, 1])) AND (checkin_face_passed = ANY (ARRAY[0, 1])))),
    CONSTRAINT ck_attendance_checkin_mode CHECK (((checkin_mode IS NULL) OR ((checkin_mode)::text = ANY ((ARRAY['SELF'::character varying, 'INSPECTOR_PROXY'::character varying, 'ADMIN_PROXY'::character varying])::text[])))),
    CONSTRAINT ck_attendance_checkout_mode CHECK (((checkout_mode IS NULL) OR ((checkout_mode)::text = ANY ((ARRAY['SELF'::character varying, 'INSPECTOR_PROXY'::character varying, 'ADMIN_PROXY'::character varying])::text[])))),
    CONSTRAINT ck_attendance_checkout_order CHECK (((checkout_at IS NULL) OR ((checkin_at IS NOT NULL) AND (checkout_at >= checkin_at)))),
    CONSTRAINT ck_attendance_checkout_type CHECK (((checkout_type IS NULL) OR ((checkout_type)::text = ANY ((ARRAY['MANUAL'::character varying, 'AUTO_GPS_LAST_SEEN'::character varying, 'AUTO_OFFICE_SCHEDULED'::character varying, 'SUPERVISOR_OVERRIDE'::character varying])::text[])))),
    CONSTRAINT ck_attendance_late_minutes CHECK ((late_minutes >= 0)),
    CONSTRAINT ck_attendance_place CHECK (((ward_id IS NULL) OR (office_id IS NULL))),
    CONSTRAINT ck_attendance_shift_type CHECK (((shift_type IS NULL) OR ((shift_type)::text = ANY ((ARRAY['MORNING'::character varying, 'EVENING'::character varying, 'NIGHT'::character varying, 'GENERAL_OFFICE'::character varying])::text[])))),
    CONSTRAINT ck_attendance_status CHECK (((status)::text = ANY ((ARRAY['PRESENT'::character varying, 'ABSENT'::character varying, 'LATE'::character varying, 'HALF_DAY'::character varying, 'HOLIDAY_OFF'::character varying, 'ON_LEAVE'::character varying, 'REGULARIZED'::character varying])::text[])))
);


--
-- Name: audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_log (
    id character varying(36) NOT NULL,
    occurred_at timestamp without time zone NOT NULL,
    actor_id character varying(36),
    actor_role character varying(20),
    action character varying(60) NOT NULL,
    entity_type character varying(40) NOT NULL,
    entity_id character varying(36),
    request_id character varying(64),
    ip character varying(45),
    details_json text
);


--
-- Name: auth_otps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_otps (
    id character varying(36) NOT NULL,
    phone character varying(10) NOT NULL,
    staff_id character varying(36) NOT NULL,
    code_hash character varying(64) NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    consumed_at timestamp without time zone,
    created_at timestamp without time zone NOT NULL
);


--
-- Name: auth_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_sessions (
    id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    refresh_hash character varying(64) NOT NULL,
    method character varying(10) NOT NULL,
    device_id character varying(100),
    user_agent character varying(200),
    ip character varying(45),
    created_at timestamp without time zone NOT NULL,
    last_refreshed_at timestamp without time zone,
    expires_at timestamp without time zone NOT NULL,
    revoked_at timestamp without time zone,
    revoke_reason character varying(20),
    CONSTRAINT ck_auth_sessions_method CHECK (((method)::text = ANY ((ARRAY['OTP'::character varying, 'PASSWORD'::character varying, 'TEST'::character varying])::text[])))
);


--
-- Name: citizen_complaints; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.citizen_complaints (
    id character varying(36) NOT NULL,
    tracking_id character varying(20) NOT NULL,
    client_uuid character varying(36),
    citizen_name character varying(100),
    citizen_phone character varying(10),
    ward_id character varying(36),
    category character varying(20) NOT NULL,
    description character varying(1000) NOT NULL,
    photo_key character varying(100),
    lat numeric(10,7),
    lng numeric(10,7),
    status character varying(20) DEFAULT 'RECEIVED'::character varying NOT NULL,
    resolved_at timestamp without time zone,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    accuracy_m numeric(8,2),
    CONSTRAINT ck_complaints_category CHECK (((category)::text = ANY ((ARRAY['GARBAGE'::character varying, 'DRAIN'::character varying, 'ROAD'::character varying, 'WATER'::character varying, 'TREE'::character varying, 'STRAY_ANIMAL'::character varying, 'OTHER'::character varying])::text[]))),
    CONSTRAINT ck_complaints_status CHECK (((status)::text = ANY ((ARRAY['RECEIVED'::character varying, 'ASSIGNED'::character varying, 'IN_PROGRESS'::character varying, 'RESOLVED'::character varying, 'CLOSED'::character varying, 'REJECTED'::character varying])::text[])))
);


--
-- Name: conversation_participants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversation_participants (
    conversation_id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    is_active smallint DEFAULT 1 NOT NULL,
    joined_at timestamp without time zone NOT NULL,
    left_at timestamp without time zone,
    last_read_at timestamp without time zone,
    CONSTRAINT ck_participants_is_active CHECK ((is_active = ANY (ARRAY[0, 1])))
);


--
-- Name: conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversations (
    id character varying(36) NOT NULL,
    conversation_key character varying(80),
    conv_type character varying(20) NOT NULL,
    title character varying(150),
    ward_id character varying(36),
    inspector_id character varying(36),
    shift_date date,
    is_archived smallint DEFAULT 0 NOT NULL,
    created_by_id character varying(36),
    last_message_at timestamp without time zone,
    created_at timestamp without time zone NOT NULL,
    deleted_at timestamp without time zone,
    CONSTRAINT ck_conversations_is_archived CHECK ((is_archived = ANY (ARRAY[0, 1]))),
    CONSTRAINT ck_conversations_squad CHECK ((((conv_type)::text <> 'SQUAD_TEAM'::text) OR ((inspector_id IS NOT NULL) AND (shift_date IS NOT NULL)))),
    CONSTRAINT ck_conversations_type CHECK (((conv_type)::text = ANY ((ARRAY['DIRECT'::character varying, 'SQUAD_TEAM'::character varying, 'WARD_BROADCAST'::character varying, 'CITY_BROADCAST'::character varying])::text[]))),
    CONSTRAINT ck_conversations_ward CHECK ((((conv_type)::text <> 'WARD_BROADCAST'::text) OR (ward_id IS NOT NULL)))
);


--
-- Name: corporation_offices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.corporation_offices (
    id character varying(36) NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(100) NOT NULL,
    name_mr character varying(100) NOT NULL,
    zone character varying(20) NOT NULL,
    premises_geojson text NOT NULL,
    buffer_meters integer DEFAULT 100 NOT NULL,
    is_active smallint DEFAULT 1 NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_offices_buffer CHECK (((buffer_meters >= 0) AND (buffer_meters <= 300))),
    CONSTRAINT ck_offices_is_active CHECK ((is_active = ANY (ARRAY[0, 1]))),
    CONSTRAINT ck_offices_zone CHECK (((zone)::text = ANY ((ARRAY['SANGLI'::character varying, 'MIRAJ'::character varying, 'KUPWAD'::character varying])::text[])))
);


--
-- Name: daily_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daily_assignments (
    id character varying(36) NOT NULL,
    client_uuid character varying(36),
    shift_date date NOT NULL,
    staff_id character varying(36) NOT NULL,
    staff_role character varying(20) NOT NULL,
    ward_id character varying(36) NOT NULL,
    ward_inspector_id character varying(36) NOT NULL,
    inspector_id character varying(36) NOT NULL,
    assignment_mode character varying(30) NOT NULL,
    is_approved smallint DEFAULT 0 NOT NULL,
    approved_by_id character varying(36),
    approved_at timestamp without time zone,
    assigned_by_id character varying(36),
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_daily_asg_approved_at CHECK (((is_approved = 0) OR (approved_at IS NOT NULL))),
    CONSTRAINT ck_daily_asg_inspector CHECK (((((staff_role)::text = 'INSPECTOR'::text) AND ((inspector_id)::text = (staff_id)::text)) OR (((staff_role)::text = 'WORKER'::text) AND ((inspector_id)::text <> (staff_id)::text)))),
    CONSTRAINT ck_daily_asg_is_approved CHECK ((is_approved = ANY (ARRAY[0, 1]))),
    CONSTRAINT ck_daily_asg_mode CHECK (((assignment_mode)::text = ANY ((ARRAY['STANDING_ROSTER'::character varying, 'ADMIN_ASSIGNED'::character varying, 'WARD_INSPECTOR_ASSIGNED'::character varying, 'INSPECTOR_SELF_PICK'::character varying, 'WORKER_SELF_JOIN'::character varying])::text[]))),
    CONSTRAINT ck_daily_asg_role CHECK (((staff_role)::text = ANY ((ARRAY['INSPECTOR'::character varying, 'WORKER'::character varying])::text[])))
);


--
-- Name: face_templates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.face_templates (
    id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    model_name character varying(40) NOT NULL,
    embedding character varying(4000) NOT NULL,
    created_by_id character varying(36) NOT NULL,
    created_at timestamp without time zone NOT NULL
);


--
-- Name: holidays; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.holidays (
    id character varying(36) NOT NULL,
    holiday_date date NOT NULL,
    name character varying(100) NOT NULL,
    name_mr character varying(100),
    holiday_type character varying(20) DEFAULT 'GAZETTE'::character varying NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_holidays_type CHECK (((holiday_type)::text = ANY ((ARRAY['GAZETTE'::character varying, 'OPTIONAL'::character varying])::text[])))
);


--
-- Name: job_locks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_locks (
    job_name character varying(50) NOT NULL,
    locked_by character varying(100),
    locked_until timestamp without time zone,
    last_run_key character varying(30),
    last_started_at timestamp without time zone,
    last_finished_at timestamp without time zone,
    last_status character varying(10),
    last_result character varying(500),
    CONSTRAINT ck_job_locks_status CHECK (((last_status IS NULL) OR ((last_status)::text = ANY ((ARRAY['RUNNING'::character varying, 'OK'::character varying, 'FAILED'::character varying])::text[]))))
);


--
-- Name: leave_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.leave_requests (
    id character varying(36) NOT NULL,
    client_uuid character varying(36),
    staff_id character varying(36) NOT NULL,
    leave_type character varying(20) NOT NULL,
    from_date date NOT NULL,
    to_date date NOT NULL,
    days_count integer NOT NULL,
    reason character varying(500),
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    reviewed_by_id character varying(36),
    reviewed_at timestamp without time zone,
    review_note character varying(500),
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_leave_dates CHECK ((to_date >= from_date)),
    CONSTRAINT ck_leave_days CHECK ((days_count > 0)),
    CONSTRAINT ck_leave_reviewed CHECK ((((status)::text = ANY ((ARRAY['PENDING'::character varying, 'CANCELLED'::character varying])::text[])) OR (reviewed_by_id IS NOT NULL))),
    CONSTRAINT ck_leave_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'APPROVED'::character varying, 'REJECTED'::character varying, 'CANCELLED'::character varying])::text[]))),
    CONSTRAINT ck_leave_type CHECK (((leave_type)::text = ANY ((ARRAY['CASUAL'::character varying, 'SICK'::character varying, 'EARNED'::character varying, 'WEEKLY_OFF'::character varying])::text[])))
);


--
-- Name: liveness_challenges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.liveness_challenges (
    id character varying(36) NOT NULL,
    subject_id character varying(36) NOT NULL,
    issued_to_id character varying(36) NOT NULL,
    actions character varying(60) NOT NULL,
    issued_at timestamp without time zone NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    used_at timestamp without time zone,
    CONSTRAINT ck_liveness_expiry CHECK ((expires_at > issued_at))
);


--
-- Name: location_pings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.location_pings (
    id character varying(36) NOT NULL,
    client_uuid character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    attendance_id character varying(36),
    lat numeric(10,7) NOT NULL,
    lng numeric(10,7) NOT NULL,
    accuracy_m numeric(8,2),
    battery_pct integer,
    in_ward smallint,
    is_mocked smallint DEFAULT 0 NOT NULL,
    is_stationary smallint DEFAULT 0 NOT NULL,
    from_offline smallint DEFAULT 0 NOT NULL,
    recorded_at timestamp without time zone NOT NULL,
    received_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_pings_battery CHECK (((battery_pct IS NULL) OR ((battery_pct >= 0) AND (battery_pct <= 100)))),
    CONSTRAINT ck_pings_bools CHECK (((is_mocked = ANY (ARRAY[0, 1])) AND (is_stationary = ANY (ARRAY[0, 1])) AND (from_offline = ANY (ARRAY[0, 1]))))
);


--
-- Name: messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messages (
    id character varying(36) NOT NULL,
    client_uuid character varying(36),
    conversation_id character varying(36) NOT NULL,
    sender_id character varying(36) NOT NULL,
    msg_type character varying(10) DEFAULT 'TEXT'::character varying NOT NULL,
    body character varying(2000),
    storage_key character varying(100),
    mime_type character varying(50),
    size_bytes integer,
    duration_sec integer,
    lat numeric(10,7),
    lng numeric(10,7),
    created_at timestamp without time zone NOT NULL,
    deleted_at timestamp without time zone,
    accuracy_m numeric(8,2),
    CONSTRAINT ck_messages_payload CHECK (((((msg_type)::text = 'TEXT'::text) AND (body IS NOT NULL)) OR (((msg_type)::text = ANY ((ARRAY['VOICE'::character varying, 'IMAGE'::character varying])::text[])) AND (storage_key IS NOT NULL)) OR (((msg_type)::text = 'LOCATION'::text) AND (lat IS NOT NULL) AND (lng IS NOT NULL)))),
    CONSTRAINT ck_messages_sizes CHECK ((((size_bytes IS NULL) OR (size_bytes >= 0)) AND ((duration_sec IS NULL) OR (duration_sec >= 0)))),
    CONSTRAINT ck_messages_type CHECK (((msg_type)::text = ANY ((ARRAY['TEXT'::character varying, 'VOICE'::character varying, 'IMAGE'::character varying, 'LOCATION'::character varying])::text[])))
);


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    "timestamp" bigint NOT NULL,
    name character varying NOT NULL
);


--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    kind character varying(20) NOT NULL,
    priority character varying(10) NOT NULL,
    title character varying(150) NOT NULL,
    title_mr character varying(150),
    body character varying(500),
    body_mr character varying(500),
    ref_type character varying(20),
    ref_id character varying(36),
    created_at timestamp without time zone NOT NULL,
    read_at timestamp without time zone,
    CONSTRAINT ck_notif_kind CHECK (((kind)::text = ANY ((ARRAY['SPOT_CHECK'::character varying, 'ALERT'::character varying, 'TASK'::character varying, 'CHAT'::character varying, 'REQUEST'::character varying, 'SYSTEM'::character varying])::text[]))),
    CONSTRAINT ck_notif_priority CHECK (((priority)::text = ANY ((ARRAY['HIGH'::character varying, 'NORMAL'::character varying])::text[])))
);


--
-- Name: privacy_consents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.privacy_consents (
    id character varying(36) NOT NULL,
    client_uuid character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    notice_version integer NOT NULL,
    decision character varying(10) NOT NULL,
    method character varying(10) NOT NULL,
    language character varying(2) NOT NULL,
    paper_ref character varying(60),
    recorded_by_id character varying(36) NOT NULL,
    decided_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_privacy_consents_decision CHECK (((decision)::text = ANY ((ARRAY['ACCEPTED'::character varying, 'DECLINED'::character varying, 'WITHDRAWN'::character varying])::text[]))),
    CONSTRAINT ck_privacy_consents_method CHECK (((method)::text = ANY ((ARRAY['APP'::character varying, 'PAPER'::character varying])::text[])))
);


--
-- Name: push_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.push_tokens (
    id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    token character varying(255) NOT NULL,
    platform character varying(10) NOT NULL,
    created_at timestamp without time zone NOT NULL,
    last_seen_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_push_platform CHECK (((platform)::text = ANY ((ARRAY['ANDROID'::character varying, 'IOS'::character varying])::text[])))
);


--
-- Name: regularization_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.regularization_requests (
    id character varying(36) NOT NULL,
    client_uuid character varying(36),
    staff_id character varying(36) NOT NULL,
    attendance_date date NOT NULL,
    reason_type character varying(30) NOT NULL,
    explanation character varying(1000) NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    reviewed_by_id character varying(36),
    reviewed_at timestamp without time zone,
    review_note character varying(500),
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    escalated_at timestamp without time zone,
    CONSTRAINT ck_regularize_reason CHECK (((reason_type)::text = ANY ((ARRAY['BATTERY_DEAD'::character varying, 'APP_CRASH'::character varying, 'FIELD_RESCUE_DUTY'::character varying, 'OUT_OF_NETWORK'::character varying, 'OTHER'::character varying, 'FACE_NOT_MATCHED'::character varying, 'GPS_FAILED'::character varying])::text[]))),
    CONSTRAINT ck_regularize_reviewed CHECK ((((status)::text = ANY ((ARRAY['PENDING'::character varying, 'CANCELLED'::character varying])::text[])) OR (reviewed_by_id IS NOT NULL))),
    CONSTRAINT ck_regularize_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'APPROVED'::character varying, 'REJECTED'::character varying, 'CANCELLED'::character varying])::text[])))
);


--
-- Name: route_summaries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.route_summaries (
    id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    summary_date date NOT NULL,
    attendance_id character varying(36),
    ward_id character varying(36),
    ping_count integer DEFAULT 0 NOT NULL,
    distance_m integer DEFAULT 0 NOT NULL,
    first_ping_at timestamp without time zone,
    last_ping_at timestamp without time zone,
    in_ward_pings integer DEFAULT 0 NOT NULL,
    out_ward_pings integer DEFAULT 0 NOT NULL,
    stationary_pings integer DEFAULT 0 NOT NULL,
    mocked_pings integer DEFAULT 0 NOT NULL,
    offline_pings integer DEFAULT 0 NOT NULL,
    max_gap_minutes integer,
    tamper_events integer DEFAULT 0 NOT NULL,
    computed_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_route_counts CHECK (((ping_count >= 0) AND (distance_m >= 0) AND ((in_ward_pings + out_ward_pings) <= ping_count) AND (stationary_pings <= ping_count) AND (mocked_pings <= ping_count) AND (offline_pings <= ping_count)))
);


--
-- Name: shifts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.shifts (
    id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    shift_date date NOT NULL,
    shift_type character varying(20) NOT NULL,
    start_time character varying(5) NOT NULL,
    end_time character varying(5) NOT NULL,
    created_by_id character varying(36),
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_shifts_end_fmt CHECK (((end_time)::text ~~ '__:__'::text)),
    CONSTRAINT ck_shifts_start_fmt CHECK (((start_time)::text ~~ '__:__'::text)),
    CONSTRAINT ck_shifts_times_differ CHECK (((start_time)::text <> (end_time)::text)),
    CONSTRAINT ck_shifts_type CHECK (((shift_type)::text = ANY ((ARRAY['MORNING'::character varying, 'EVENING'::character varying, 'NIGHT'::character varying, 'GENERAL_OFFICE'::character varying])::text[])))
);


--
-- Name: spot_checks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.spot_checks (
    id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    ward_id character varying(36),
    shift_date date NOT NULL,
    trigger_type character varying(20) NOT NULL,
    initiated_by_id character varying(36),
    reason character varying(500),
    status character varying(20) DEFAULT 'SCHEDULED'::character varying NOT NULL,
    scheduled_at timestamp without time zone NOT NULL,
    notified_at timestamp without time zone,
    due_at timestamp without time zone,
    snooze_count integer DEFAULT 0 NOT NULL,
    response_client_uuid character varying(36),
    responded_at timestamp without time zone,
    response_lat numeric(10,7),
    response_lng numeric(10,7),
    response_accuracy_m numeric(8,2),
    response_in_geofence smallint,
    face_score numeric(5,4),
    escalated_at timestamp without time zone,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_spot_initiator CHECK ((((trigger_type)::text = 'RANDOM'::text) OR (initiated_by_id IS NOT NULL))),
    CONSTRAINT ck_spot_snooze CHECK (((snooze_count >= 0) AND (snooze_count <= 1))),
    CONSTRAINT ck_spot_status CHECK (((status)::text = ANY ((ARRAY['SCHEDULED'::character varying, 'NOTIFIED'::character varying, 'SNOOZED'::character varying, 'VERIFIED'::character varying, 'MISSED'::character varying, 'FACE_MISMATCH'::character varying, 'OUT_OF_GEOFENCE'::character varying, 'UNREACHABLE'::character varying, 'CANCELLED'::character varying])::text[]))),
    CONSTRAINT ck_spot_trigger CHECK (((trigger_type)::text = ANY ((ARRAY['RANDOM'::character varying, 'SENIOR_MANUAL'::character varying])::text[])))
);


--
-- Name: staff; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.staff (
    id character varying(36) NOT NULL,
    employee_code character varying(20) NOT NULL,
    full_name character varying(100) NOT NULL,
    full_name_mr character varying(100),
    phone character varying(10) NOT NULL,
    role character varying(20) NOT NULL,
    home_ward_id character varying(36),
    office_id character varying(36),
    reports_to_id character varying(36),
    department character varying(100),
    shift_start character varying(5) NOT NULL,
    shift_end character varying(5) NOT NULL,
    password_hash character varying(100),
    is_active smallint DEFAULT 1 NOT NULL,
    deactivated_at timestamp without time zone,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    failed_logins integer DEFAULT 0 NOT NULL,
    locked_until timestamp without time zone,
    CONSTRAINT ck_staff_is_active CHECK ((is_active = ANY (ARRAY[0, 1]))),
    CONSTRAINT ck_staff_role CHECK (((role)::text = ANY ((ARRAY['ADMIN'::character varying, 'WARD_INSPECTOR'::character varying, 'INSPECTOR'::character varying, 'WORKER'::character varying, 'OFFICE_STAFF'::character varying])::text[])))
);


--
-- Name: standing_rosters; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.standing_rosters (
    id character varying(36) NOT NULL,
    ward_id character varying(36) NOT NULL,
    ward_inspector_id character varying(36) NOT NULL,
    inspector_id character varying(36) NOT NULL,
    worker_id character varying(36) NOT NULL,
    is_active smallint DEFAULT 1 NOT NULL,
    created_by_id character varying(36),
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_rosters_distinct CHECK (((worker_id)::text <> (inspector_id)::text)),
    CONSTRAINT ck_rosters_is_active CHECK ((is_active = ANY (ARRAY[0, 1])))
);


--
-- Name: tamper_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tamper_events (
    id character varying(36) NOT NULL,
    client_uuid character varying(36),
    staff_id character varying(36) NOT NULL,
    event_type character varying(30) NOT NULL,
    source character varying(10) NOT NULL,
    started_at timestamp without time zone NOT NULL,
    resolved_at timestamp without time zone,
    last_lat numeric(10,7),
    last_lng numeric(10,7),
    created_at timestamp without time zone NOT NULL,
    last_accuracy_m numeric(8,2),
    CONSTRAINT ck_tamper_event_type CHECK (((event_type)::text = ANY ((ARRAY['GPS_DISABLED'::character varying, 'PERMISSION_REVOKED'::character varying, 'AIRPLANE_MODE'::character varying, 'DATA_DISABLED'::character varying, 'DEVICE_OFFLINE'::character varying, 'MOCK_LOCATION'::character varying, 'SILENT_GAP'::character varying])::text[]))),
    CONSTRAINT ck_tamper_order CHECK (((resolved_at IS NULL) OR (resolved_at >= started_at))),
    CONSTRAINT ck_tamper_source CHECK (((source)::text = ANY ((ARRAY['DEVICE'::character varying, 'SERVER'::character varying])::text[])))
);


--
-- Name: task_updates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.task_updates (
    id character varying(36) NOT NULL,
    client_uuid character varying(36),
    task_id character varying(36) NOT NULL,
    staff_id character varying(36) NOT NULL,
    from_status character varying(20) NOT NULL,
    to_status character varying(20) NOT NULL,
    note character varying(1000),
    photo_key character varying(100),
    lat numeric(10,7),
    lng numeric(10,7),
    created_at timestamp without time zone NOT NULL,
    accuracy_m numeric(8,2)
);


--
-- Name: tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tasks (
    id character varying(36) NOT NULL,
    title character varying(200) NOT NULL,
    title_mr character varying(200),
    description character varying(1000),
    priority character varying(10) DEFAULT 'NORMAL'::character varying NOT NULL,
    status character varying(20) DEFAULT 'OPEN'::character varying NOT NULL,
    ward_id character varying(36),
    assigned_to_id character varying(36),
    created_by_id character varying(36) NOT NULL,
    complaint_id character varying(36),
    location_lat numeric(10,7),
    location_lng numeric(10,7),
    location_label character varying(200),
    due_at timestamp without time zone,
    started_at timestamp without time zone,
    submitted_at timestamp without time zone,
    closed_at timestamp without time zone,
    before_photo_key character varying(100),
    after_photo_key character varying(100),
    completion_note character varying(1000),
    rejection_reason character varying(500),
    rejection_count integer DEFAULT 0 NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_tasks_priority CHECK (((priority)::text = ANY ((ARRAY['URGENT'::character varying, 'NORMAL'::character varying, 'LOW'::character varying])::text[]))),
    CONSTRAINT ck_tasks_rejection_count CHECK ((rejection_count >= 0)),
    CONSTRAINT ck_tasks_status CHECK (((status)::text = ANY ((ARRAY['OPEN'::character varying, 'IN_PROGRESS'::character varying, 'SUBMITTED'::character varying, 'APPROVED'::character varying, 'REJECTED'::character varying, 'ESCALATED'::character varying, 'CLOSED'::character varying])::text[])))
);


--
-- Name: uploads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uploads (
    id character varying(36) NOT NULL,
    client_uuid character varying(36) NOT NULL,
    owner_staff_id character varying(36) NOT NULL,
    kind character varying(20) NOT NULL,
    content_type character varying(30) NOT NULL,
    size_bytes integer NOT NULL,
    sha256 character varying(64) NOT NULL,
    storage_path character varying(200) NOT NULL,
    created_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_uploads_kind CHECK (((kind)::text = ANY ((ARRAY['TASK_PHOTO'::character varying, 'VOICE_NOTE'::character varying])::text[]))),
    CONSTRAINT ck_uploads_size CHECK ((size_bytes > 0))
);


--
-- Name: ward_daily_summaries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ward_daily_summaries (
    id character varying(36) NOT NULL,
    ward_id character varying(36) NOT NULL,
    summary_date date NOT NULL,
    assigned_count integer DEFAULT 0 NOT NULL,
    present_count integer DEFAULT 0 NOT NULL,
    late_count integer DEFAULT 0 NOT NULL,
    half_day_count integer DEFAULT 0 NOT NULL,
    absent_count integer DEFAULT 0 NOT NULL,
    on_leave_count integer DEFAULT 0 NOT NULL,
    proxy_count integer DEFAULT 0 NOT NULL,
    auto_checkout_count integer DEFAULT 0 NOT NULL,
    suspicious_count integer DEFAULT 0 NOT NULL,
    distance_m integer DEFAULT 0 NOT NULL,
    computed_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_ward_summary_counts CHECK (((assigned_count >= 0) AND (present_count >= 0) AND (absent_count >= 0) AND (late_count <= present_count) AND (half_day_count <= present_count)))
);


--
-- Name: wards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wards (
    id character varying(36) NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(100) NOT NULL,
    name_mr character varying(100) NOT NULL,
    zone character varying(20) NOT NULL,
    boundary_geojson text NOT NULL,
    is_active smallint DEFAULT 1 NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_wards_is_active CHECK ((is_active = ANY (ARRAY[0, 1]))),
    CONSTRAINT ck_wards_zone CHECK (((zone)::text = ANY ((ARRAY['SANGLI'::character varying, 'MIRAJ'::character varying, 'KUPWAD'::character varying])::text[])))
);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: audit_log PK_07fefa57f7f5ab8fc3f52b3ed0b; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log
    ADD CONSTRAINT "PK_07fefa57f7f5ab8fc3f52b3ed0b" PRIMARY KEY (id);


--
-- Name: face_templates PK_0a675b50a38affc9583291e69e5; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.face_templates
    ADD CONSTRAINT "PK_0a675b50a38affc9583291e69e5" PRIMARY KEY (id);


--
-- Name: citizen_complaints PK_0a6921c47797ffafa7a3e1929d6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.citizen_complaints
    ADD CONSTRAINT "PK_0a6921c47797ffafa7a3e1929d6" PRIMARY KEY (id);


--
-- Name: messages PK_18325f38ae6de43878487eff986; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT "PK_18325f38ae6de43878487eff986" PRIMARY KEY (id);


--
-- Name: job_locks PK_28dd818a614f25d49fe3030b35f; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_locks
    ADD CONSTRAINT "PK_28dd818a614f25d49fe3030b35f" PRIMARY KEY (job_name);


--
-- Name: push_tokens PK_32734e87f299c29ca3878861f4f; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.push_tokens
    ADD CONSTRAINT "PK_32734e87f299c29ca3878861f4f" PRIMARY KEY (id);


--
-- Name: holidays PK_3646bdd4c3817d954d830881dfe; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.holidays
    ADD CONSTRAINT "PK_3646bdd4c3817d954d830881dfe" PRIMARY KEY (id);


--
-- Name: privacy_consents PK_502e1c7487d91663dec93ef9170; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.privacy_consents
    ADD CONSTRAINT "PK_502e1c7487d91663dec93ef9170" PRIMARY KEY (id);


--
-- Name: daily_assignments PK_5202a847f9e475b50635e342a0a; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_assignments
    ADD CONSTRAINT "PK_5202a847f9e475b50635e342a0a" PRIMARY KEY (id);


--
-- Name: alerts PK_60f895662df096bfcdfab7f4b96; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT "PK_60f895662df096bfcdfab7f4b96" PRIMARY KEY (id);


--
-- Name: auth_sessions PK_641507381f32580e8479efc36cd; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_sessions
    ADD CONSTRAINT "PK_641507381f32580e8479efc36cd" PRIMARY KEY (id);


--
-- Name: corporation_offices PK_6555dd44917f1ce22baa6558002; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.corporation_offices
    ADD CONSTRAINT "PK_6555dd44917f1ce22baa6558002" PRIMARY KEY (id);


--
-- Name: notifications PK_6a72c3c0f683f6462415e653c3a; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT "PK_6a72c3c0f683f6462415e653c3a" PRIMARY KEY (id);


--
-- Name: task_updates PK_728ca21067b8f88bca4fb0a71dd; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_updates
    ADD CONSTRAINT "PK_728ca21067b8f88bca4fb0a71dd" PRIMARY KEY (id);


--
-- Name: conversation_participants PK_799e61238a21246f575fe6b1ec7; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversation_participants
    ADD CONSTRAINT "PK_799e61238a21246f575fe6b1ec7" PRIMARY KEY (conversation_id, staff_id);


--
-- Name: shifts PK_84d692e367e4d6cdf045828768c; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT "PK_84d692e367e4d6cdf045828768c" PRIMARY KEY (id);


--
-- Name: migrations PK_8c82d7f526340ab734260ea46be; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT "PK_8c82d7f526340ab734260ea46be" PRIMARY KEY (id);


--
-- Name: tasks PK_8d12ff38fcc62aaba2cab748772; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT "PK_8d12ff38fcc62aaba2cab748772" PRIMARY KEY (id);


--
-- Name: spot_checks PK_947f4b110132b3eee3ef39df1d1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spot_checks
    ADD CONSTRAINT "PK_947f4b110132b3eee3ef39df1d1" PRIMARY KEY (id);


--
-- Name: tamper_events PK_951eecae3b523a0adf5b7484135; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tamper_events
    ADD CONSTRAINT "PK_951eecae3b523a0adf5b7484135" PRIMARY KEY (id);


--
-- Name: ward_daily_summaries PK_9bad87ea3a5705fada94cd8a3ff; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ward_daily_summaries
    ADD CONSTRAINT "PK_9bad87ea3a5705fada94cd8a3ff" PRIMARY KEY (id);


--
-- Name: regularization_requests PK_a21cb61429458320cfa4868998c; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regularization_requests
    ADD CONSTRAINT "PK_a21cb61429458320cfa4868998c" PRIMARY KEY (id);


--
-- Name: auth_otps PK_b486cc6a733e8caa0e8f1bd0ca2; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_otps
    ADD CONSTRAINT "PK_b486cc6a733e8caa0e8f1bd0ca2" PRIMARY KEY (id);


--
-- Name: location_pings PK_b666c5c0408c8bd318811640532; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.location_pings
    ADD CONSTRAINT "PK_b666c5c0408c8bd318811640532" PRIMARY KEY (id);


--
-- Name: liveness_challenges PK_c42a84baaecb368df713176b189; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.liveness_challenges
    ADD CONSTRAINT "PK_c42a84baaecb368df713176b189" PRIMARY KEY (id);


--
-- Name: route_summaries PK_c58e99697b62aea9cc48516f152; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.route_summaries
    ADD CONSTRAINT "PK_c58e99697b62aea9cc48516f152" PRIMARY KEY (id);


--
-- Name: uploads PK_d1781d1eedd7459314f60f39bd3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uploads
    ADD CONSTRAINT "PK_d1781d1eedd7459314f60f39bd3" PRIMARY KEY (id);


--
-- Name: leave_requests PK_d3abcf9a16cef1450129e06fa9f; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_requests
    ADD CONSTRAINT "PK_d3abcf9a16cef1450129e06fa9f" PRIMARY KEY (id);


--
-- Name: standing_rosters PK_d5c1b90369e0ef4d3b61652640c; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.standing_rosters
    ADD CONSTRAINT "PK_d5c1b90369e0ef4d3b61652640c" PRIMARY KEY (id);


--
-- Name: staff PK_e4ee98bb552756c180aec1e854a; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT "PK_e4ee98bb552756c180aec1e854a" PRIMARY KEY (id);


--
-- Name: attendance_logs PK_e78c28cf950bd06d614ae09f26b; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT "PK_e78c28cf950bd06d614ae09f26b" PRIMARY KEY (id);


--
-- Name: conversations PK_ee34f4f7ced4ec8681f26bf04ef; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT "PK_ee34f4f7ced4ec8681f26bf04ef" PRIMARY KEY (id);


--
-- Name: wards PK_f67afa72e02ac056570c0dde279; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wards
    ADD CONSTRAINT "PK_f67afa72e02ac056570c0dde279" PRIMARY KEY (id);


--
-- Name: wards UQ_24f16d2207b1dcb6ce07d81d20f; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wards
    ADD CONSTRAINT "UQ_24f16d2207b1dcb6ce07d81d20f" UNIQUE (code);


--
-- Name: citizen_complaints UQ_2709358b3018d2780e41381695a; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.citizen_complaints
    ADD CONSTRAINT "UQ_2709358b3018d2780e41381695a" UNIQUE (tracking_id);


--
-- Name: standing_rosters UQ_3e2af900bac737033981180d682; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.standing_rosters
    ADD CONSTRAINT "UQ_3e2af900bac737033981180d682" UNIQUE (worker_id);


--
-- Name: staff UQ_4d4956f0d921cf205e2c34e130b; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT "UQ_4d4956f0d921cf205e2c34e130b" UNIQUE (phone);


--
-- Name: staff UQ_a5ee449a2d4add916aa5c44611a; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT "UQ_a5ee449a2d4add916aa5c44611a" UNIQUE (employee_code);


--
-- Name: corporation_offices UQ_b6f2c9ba45e2e99855b01c5aa1d; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.corporation_offices
    ADD CONSTRAINT "UQ_b6f2c9ba45e2e99855b01c5aa1d" UNIQUE (code);


--
-- Name: holidays UQ_f274f2003325dd6a0bc9d660a05; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.holidays
    ADD CONSTRAINT "UQ_f274f2003325dd6a0bc9d660a05" UNIQUE (holiday_date);


--
-- Name: alerts uq_alerts_dedupe_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT uq_alerts_dedupe_key UNIQUE (dedupe_key);


--
-- Name: attendance_logs uq_attendance_checkin_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT uq_attendance_checkin_uuid UNIQUE (checkin_client_uuid);


--
-- Name: attendance_logs uq_attendance_checkout_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT uq_attendance_checkout_uuid UNIQUE (checkout_client_uuid);


--
-- Name: attendance_logs uq_attendance_staff_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT uq_attendance_staff_date UNIQUE (staff_id, attendance_date);


--
-- Name: citizen_complaints uq_complaints_client_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.citizen_complaints
    ADD CONSTRAINT uq_complaints_client_uuid UNIQUE (client_uuid);


--
-- Name: conversations uq_conversations_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT uq_conversations_key UNIQUE (conversation_key);


--
-- Name: daily_assignments uq_daily_asg_client_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_assignments
    ADD CONSTRAINT uq_daily_asg_client_uuid UNIQUE (client_uuid);


--
-- Name: daily_assignments uq_daily_asg_date_staff; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_assignments
    ADD CONSTRAINT uq_daily_asg_date_staff UNIQUE (shift_date, staff_id);


--
-- Name: leave_requests uq_leave_client_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_requests
    ADD CONSTRAINT uq_leave_client_uuid UNIQUE (client_uuid);


--
-- Name: messages uq_messages_client_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT uq_messages_client_uuid UNIQUE (client_uuid);


--
-- Name: location_pings uq_pings_client_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.location_pings
    ADD CONSTRAINT uq_pings_client_uuid UNIQUE (client_uuid);


--
-- Name: privacy_consents uq_privacy_consents_client; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.privacy_consents
    ADD CONSTRAINT uq_privacy_consents_client UNIQUE (client_uuid);


--
-- Name: push_tokens uq_push_tokens_token; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.push_tokens
    ADD CONSTRAINT uq_push_tokens_token UNIQUE (token);


--
-- Name: regularization_requests uq_regularize_client_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regularization_requests
    ADD CONSTRAINT uq_regularize_client_uuid UNIQUE (client_uuid);


--
-- Name: route_summaries uq_route_staff_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.route_summaries
    ADD CONSTRAINT uq_route_staff_date UNIQUE (staff_id, summary_date);


--
-- Name: shifts uq_shifts_staff_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT uq_shifts_staff_date UNIQUE (staff_id, shift_date);


--
-- Name: spot_checks uq_spot_response_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spot_checks
    ADD CONSTRAINT uq_spot_response_uuid UNIQUE (response_client_uuid);


--
-- Name: tamper_events uq_tamper_client_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tamper_events
    ADD CONSTRAINT uq_tamper_client_uuid UNIQUE (client_uuid);


--
-- Name: task_updates uq_task_updates_client_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_updates
    ADD CONSTRAINT uq_task_updates_client_uuid UNIQUE (client_uuid);


--
-- Name: uploads uq_uploads_client_uuid; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uploads
    ADD CONSTRAINT uq_uploads_client_uuid UNIQUE (client_uuid);


--
-- Name: ward_daily_summaries uq_ward_summary_date; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ward_daily_summaries
    ADD CONSTRAINT uq_ward_summary_date UNIQUE (ward_id, summary_date);


--
-- Name: ix_alerts_open_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alerts_open_time ON public.alerts USING btree (is_resolved, triggered_at);


--
-- Name: ix_alerts_staff_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alerts_staff_time ON public.alerts USING btree (staff_id, triggered_at);


--
-- Name: ix_alerts_ward_open; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alerts_ward_open ON public.alerts USING btree (ward_id, is_resolved, triggered_at);


--
-- Name: ix_attendance_date_office; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_attendance_date_office ON public.attendance_logs USING btree (attendance_date, office_id);


--
-- Name: ix_attendance_date_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_attendance_date_status ON public.attendance_logs USING btree (attendance_date, status);


--
-- Name: ix_attendance_date_ward; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_attendance_date_ward ON public.attendance_logs USING btree (attendance_date, ward_id);


--
-- Name: ix_audit_actor_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_audit_actor_time ON public.audit_log USING btree (actor_id, occurred_at);


--
-- Name: ix_audit_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_audit_entity ON public.audit_log USING btree (entity_type, entity_id);


--
-- Name: ix_audit_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_audit_time ON public.audit_log USING btree (occurred_at);


--
-- Name: ix_auth_otps_phone_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auth_otps_phone_created ON public.auth_otps USING btree (phone, created_at);


--
-- Name: ix_auth_otps_staff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auth_otps_staff ON public.auth_otps USING btree (staff_id);


--
-- Name: ix_auth_sessions_staff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auth_sessions_staff ON public.auth_sessions USING btree (staff_id);


--
-- Name: ix_complaints_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_complaints_created ON public.citizen_complaints USING btree (created_at);


--
-- Name: ix_complaints_ward_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_complaints_ward_status ON public.citizen_complaints USING btree (ward_id, status);


--
-- Name: ix_conversations_type_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_conversations_type_date ON public.conversations USING btree (conv_type, shift_date);


--
-- Name: ix_conversations_ward; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_conversations_ward ON public.conversations USING btree (ward_id);


--
-- Name: ix_daily_asg_date_inspector; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_daily_asg_date_inspector ON public.daily_assignments USING btree (shift_date, inspector_id);


--
-- Name: ix_daily_asg_date_ward; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_daily_asg_date_ward ON public.daily_assignments USING btree (shift_date, ward_id);


--
-- Name: ix_face_templates_staff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_face_templates_staff ON public.face_templates USING btree (staff_id, model_name);


--
-- Name: ix_leave_staff_from; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_leave_staff_from ON public.leave_requests USING btree (staff_id, from_date);


--
-- Name: ix_leave_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_leave_status ON public.leave_requests USING btree (status);


--
-- Name: ix_liveness_expires; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_liveness_expires ON public.liveness_challenges USING btree (expires_at);


--
-- Name: ix_messages_conv_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_messages_conv_time ON public.messages USING btree (conversation_id, created_at);


--
-- Name: ix_messages_sender; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_messages_sender ON public.messages USING btree (sender_id);


--
-- Name: ix_messages_type_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_messages_type_time ON public.messages USING btree (msg_type, created_at);


--
-- Name: ix_notif_staff_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notif_staff_time ON public.notifications USING btree (staff_id, created_at);


--
-- Name: ix_participants_staff_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_participants_staff_active ON public.conversation_participants USING btree (staff_id, is_active);


--
-- Name: ix_pings_recorded; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pings_recorded ON public.location_pings USING btree (recorded_at);


--
-- Name: ix_pings_staff_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pings_staff_time ON public.location_pings USING btree (staff_id, recorded_at);


--
-- Name: ix_privacy_consents_staff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_privacy_consents_staff ON public.privacy_consents USING btree (staff_id, decided_at);


--
-- Name: ix_push_staff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_push_staff ON public.push_tokens USING btree (staff_id);


--
-- Name: ix_regularize_staff_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_regularize_staff_date ON public.regularization_requests USING btree (staff_id, attendance_date);


--
-- Name: ix_regularize_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_regularize_status ON public.regularization_requests USING btree (status);


--
-- Name: ix_rosters_inspector; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rosters_inspector ON public.standing_rosters USING btree (inspector_id);


--
-- Name: ix_rosters_ward; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rosters_ward ON public.standing_rosters USING btree (ward_id);


--
-- Name: ix_rosters_ward_inspector; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rosters_ward_inspector ON public.standing_rosters USING btree (ward_inspector_id);


--
-- Name: ix_route_date_ward; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_route_date_ward ON public.route_summaries USING btree (summary_date, ward_id);


--
-- Name: ix_shifts_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_shifts_date ON public.shifts USING btree (shift_date);


--
-- Name: ix_spot_staff_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_spot_staff_date ON public.spot_checks USING btree (staff_id, shift_date);


--
-- Name: ix_spot_status_due; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_spot_status_due ON public.spot_checks USING btree (status, due_at);


--
-- Name: ix_staff_home_ward; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_staff_home_ward ON public.staff USING btree (home_ward_id);


--
-- Name: ix_staff_office; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_staff_office ON public.staff USING btree (office_id);


--
-- Name: ix_staff_reports_to; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_staff_reports_to ON public.staff USING btree (reports_to_id);


--
-- Name: ix_staff_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_staff_role ON public.staff USING btree (role);


--
-- Name: ix_tamper_staff_started; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_tamper_staff_started ON public.tamper_events USING btree (staff_id, started_at);


--
-- Name: ix_task_updates_task_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_task_updates_task_time ON public.task_updates USING btree (task_id, created_at);


--
-- Name: ix_tasks_assignee_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_tasks_assignee_status ON public.tasks USING btree (assigned_to_id, status);


--
-- Name: ix_tasks_complaint; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_tasks_complaint ON public.tasks USING btree (complaint_id);


--
-- Name: ix_tasks_status_due; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_tasks_status_due ON public.tasks USING btree (status, due_at);


--
-- Name: ix_tasks_ward_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_tasks_ward_status ON public.tasks USING btree (ward_id, status);


--
-- Name: ix_uploads_owner_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_uploads_owner_time ON public.uploads USING btree (owner_staff_id, created_at);


--
-- Name: ix_ward_summary_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_ward_summary_date ON public.ward_daily_summaries USING btree (summary_date);


--
-- Name: ix_wards_zone; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_wards_zone ON public.wards USING btree (zone);


--
-- Name: alerts fk_alerts_resolved_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT fk_alerts_resolved_by FOREIGN KEY (resolved_by_id) REFERENCES public.staff(id);


--
-- Name: alerts fk_alerts_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT fk_alerts_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: alerts fk_alerts_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT fk_alerts_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- Name: attendance_logs fk_attendance_assignment; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT fk_attendance_assignment FOREIGN KEY (assignment_id) REFERENCES public.daily_assignments(id);


--
-- Name: attendance_logs fk_attendance_checkin_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT fk_attendance_checkin_by FOREIGN KEY (checkin_marked_by_id) REFERENCES public.staff(id);


--
-- Name: attendance_logs fk_attendance_checkout_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT fk_attendance_checkout_by FOREIGN KEY (checkout_marked_by_id) REFERENCES public.staff(id);


--
-- Name: attendance_logs fk_attendance_office; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT fk_attendance_office FOREIGN KEY (office_id) REFERENCES public.corporation_offices(id);


--
-- Name: attendance_logs fk_attendance_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT fk_attendance_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: attendance_logs fk_attendance_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT fk_attendance_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- Name: auth_otps fk_auth_otps_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_otps
    ADD CONSTRAINT fk_auth_otps_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: auth_sessions fk_auth_sessions_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_sessions
    ADD CONSTRAINT fk_auth_sessions_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: citizen_complaints fk_complaints_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.citizen_complaints
    ADD CONSTRAINT fk_complaints_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- Name: conversations fk_conversations_created_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT fk_conversations_created_by FOREIGN KEY (created_by_id) REFERENCES public.staff(id);


--
-- Name: conversations fk_conversations_inspector; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT fk_conversations_inspector FOREIGN KEY (inspector_id) REFERENCES public.staff(id);


--
-- Name: conversations fk_conversations_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT fk_conversations_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- Name: daily_assignments fk_daily_asg_approved_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_assignments
    ADD CONSTRAINT fk_daily_asg_approved_by FOREIGN KEY (approved_by_id) REFERENCES public.staff(id);


--
-- Name: daily_assignments fk_daily_asg_assigned_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_assignments
    ADD CONSTRAINT fk_daily_asg_assigned_by FOREIGN KEY (assigned_by_id) REFERENCES public.staff(id);


--
-- Name: daily_assignments fk_daily_asg_inspector; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_assignments
    ADD CONSTRAINT fk_daily_asg_inspector FOREIGN KEY (inspector_id) REFERENCES public.staff(id);


--
-- Name: daily_assignments fk_daily_asg_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_assignments
    ADD CONSTRAINT fk_daily_asg_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: daily_assignments fk_daily_asg_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_assignments
    ADD CONSTRAINT fk_daily_asg_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- Name: daily_assignments fk_daily_asg_ward_inspector; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_assignments
    ADD CONSTRAINT fk_daily_asg_ward_inspector FOREIGN KEY (ward_inspector_id) REFERENCES public.staff(id);


--
-- Name: face_templates fk_face_templates_creator; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.face_templates
    ADD CONSTRAINT fk_face_templates_creator FOREIGN KEY (created_by_id) REFERENCES public.staff(id);


--
-- Name: face_templates fk_face_templates_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.face_templates
    ADD CONSTRAINT fk_face_templates_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: leave_requests fk_leave_reviewed_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_requests
    ADD CONSTRAINT fk_leave_reviewed_by FOREIGN KEY (reviewed_by_id) REFERENCES public.staff(id);


--
-- Name: leave_requests fk_leave_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_requests
    ADD CONSTRAINT fk_leave_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: liveness_challenges fk_liveness_issued_to; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.liveness_challenges
    ADD CONSTRAINT fk_liveness_issued_to FOREIGN KEY (issued_to_id) REFERENCES public.staff(id);


--
-- Name: liveness_challenges fk_liveness_subject; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.liveness_challenges
    ADD CONSTRAINT fk_liveness_subject FOREIGN KEY (subject_id) REFERENCES public.staff(id);


--
-- Name: messages fk_messages_conversation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT fk_messages_conversation FOREIGN KEY (conversation_id) REFERENCES public.conversations(id);


--
-- Name: messages fk_messages_sender; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT fk_messages_sender FOREIGN KEY (sender_id) REFERENCES public.staff(id);


--
-- Name: notifications fk_notif_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notif_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: conversation_participants fk_participants_conversation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversation_participants
    ADD CONSTRAINT fk_participants_conversation FOREIGN KEY (conversation_id) REFERENCES public.conversations(id);


--
-- Name: conversation_participants fk_participants_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversation_participants
    ADD CONSTRAINT fk_participants_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: location_pings fk_pings_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.location_pings
    ADD CONSTRAINT fk_pings_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: privacy_consents fk_privacy_consents_recorder; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.privacy_consents
    ADD CONSTRAINT fk_privacy_consents_recorder FOREIGN KEY (recorded_by_id) REFERENCES public.staff(id);


--
-- Name: privacy_consents fk_privacy_consents_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.privacy_consents
    ADD CONSTRAINT fk_privacy_consents_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: push_tokens fk_push_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.push_tokens
    ADD CONSTRAINT fk_push_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: regularization_requests fk_regularize_reviewed_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regularization_requests
    ADD CONSTRAINT fk_regularize_reviewed_by FOREIGN KEY (reviewed_by_id) REFERENCES public.staff(id);


--
-- Name: regularization_requests fk_regularize_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regularization_requests
    ADD CONSTRAINT fk_regularize_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: standing_rosters fk_rosters_created_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.standing_rosters
    ADD CONSTRAINT fk_rosters_created_by FOREIGN KEY (created_by_id) REFERENCES public.staff(id);


--
-- Name: standing_rosters fk_rosters_inspector; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.standing_rosters
    ADD CONSTRAINT fk_rosters_inspector FOREIGN KEY (inspector_id) REFERENCES public.staff(id);


--
-- Name: standing_rosters fk_rosters_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.standing_rosters
    ADD CONSTRAINT fk_rosters_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- Name: standing_rosters fk_rosters_ward_inspector; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.standing_rosters
    ADD CONSTRAINT fk_rosters_ward_inspector FOREIGN KEY (ward_inspector_id) REFERENCES public.staff(id);


--
-- Name: standing_rosters fk_rosters_worker; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.standing_rosters
    ADD CONSTRAINT fk_rosters_worker FOREIGN KEY (worker_id) REFERENCES public.staff(id);


--
-- Name: route_summaries fk_route_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.route_summaries
    ADD CONSTRAINT fk_route_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: route_summaries fk_route_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.route_summaries
    ADD CONSTRAINT fk_route_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- Name: shifts fk_shifts_created_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT fk_shifts_created_by FOREIGN KEY (created_by_id) REFERENCES public.staff(id);


--
-- Name: shifts fk_shifts_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shifts
    ADD CONSTRAINT fk_shifts_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: spot_checks fk_spot_initiated_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spot_checks
    ADD CONSTRAINT fk_spot_initiated_by FOREIGN KEY (initiated_by_id) REFERENCES public.staff(id);


--
-- Name: spot_checks fk_spot_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spot_checks
    ADD CONSTRAINT fk_spot_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: spot_checks fk_spot_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spot_checks
    ADD CONSTRAINT fk_spot_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- Name: staff fk_staff_home_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT fk_staff_home_ward FOREIGN KEY (home_ward_id) REFERENCES public.wards(id);


--
-- Name: staff fk_staff_office; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT fk_staff_office FOREIGN KEY (office_id) REFERENCES public.corporation_offices(id);


--
-- Name: staff fk_staff_reports_to; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT fk_staff_reports_to FOREIGN KEY (reports_to_id) REFERENCES public.staff(id);


--
-- Name: tamper_events fk_tamper_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tamper_events
    ADD CONSTRAINT fk_tamper_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: task_updates fk_task_updates_staff; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_updates
    ADD CONSTRAINT fk_task_updates_staff FOREIGN KEY (staff_id) REFERENCES public.staff(id);


--
-- Name: task_updates fk_task_updates_task; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_updates
    ADD CONSTRAINT fk_task_updates_task FOREIGN KEY (task_id) REFERENCES public.tasks(id);


--
-- Name: tasks fk_tasks_assigned_to; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT fk_tasks_assigned_to FOREIGN KEY (assigned_to_id) REFERENCES public.staff(id);


--
-- Name: tasks fk_tasks_complaint; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT fk_tasks_complaint FOREIGN KEY (complaint_id) REFERENCES public.citizen_complaints(id);


--
-- Name: tasks fk_tasks_created_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT fk_tasks_created_by FOREIGN KEY (created_by_id) REFERENCES public.staff(id);


--
-- Name: tasks fk_tasks_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT fk_tasks_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- Name: uploads fk_uploads_owner; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uploads
    ADD CONSTRAINT fk_uploads_owner FOREIGN KEY (owner_staff_id) REFERENCES public.staff(id);


--
-- Name: ward_daily_summaries fk_ward_summary_ward; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ward_daily_summaries
    ADD CONSTRAINT fk_ward_summary_ward FOREIGN KEY (ward_id) REFERENCES public.wards(id);


--
-- PostgreSQL database dump complete
--

\unrestrict 97x5eeNNUBLN6UPZaT9n6U7eEFfZcEDLrs0adDbI50tn5ZYYlNZ9dbLCxwjO9X2


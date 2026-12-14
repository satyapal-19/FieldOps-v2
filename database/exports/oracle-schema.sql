-- FieldOps schema for Oracle, exported from the migrations as run on XE 21c.
-- The migrations are the source of truth; run them with `npm run migration:run` where you can.

CREATE TABLE "alerts" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"dedupe_key" VARCHAR2(120), 
	"staff_id" VARCHAR2(36), 
	"ward_id" VARCHAR2(36), 
	"alert_type" VARCHAR2(30) NOT NULL ENABLE, 
	"severity" VARCHAR2(10) NOT NULL ENABLE, 
	"message" NVARCHAR2(500) NOT NULL ENABLE, 
	"message_mr" NVARCHAR2(500), 
	"details_json" CLOB, 
	"is_resolved" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"triggered_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"resolved_at" TIMESTAMP (6), 
	"resolved_by_id" VARCHAR2(36), 
	"resolution_note" NVARCHAR2(500), 
	 CONSTRAINT "ck_alerts_severity" CHECK ("severity" IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL')) ENABLE, 
	 CONSTRAINT "ck_alerts_is_resolved" CHECK ("is_resolved" IN (0, 1)) ENABLE, 
	 CONSTRAINT "ck_alerts_resolved_at" CHECK ("is_resolved" = 0 OR "resolved_at" IS NOT NULL) ENABLE, 
	 CONSTRAINT "PK_60f895662df096bfcdfab7f4b96" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_alerts_dedupe_key" UNIQUE ("dedupe_key")
  USING INDEX  ENABLE, 
	 CONSTRAINT "ck_alerts_type" CHECK ("alert_type" IN ('LATE_CHECKIN', 'OUT_OF_ZONE', 'MISSED_SPOT_CHECK', 'GHOST_PUNCH', 'ABSENT', 'TAMPER_DETECTED', 'STATIONARY_TOO_LONG', 'TASK_OVERDUE', 'REPEATED_LATE', 'NOT_CHECKED_IN')) ENABLE
   ) ;

CREATE TABLE "attendance_logs" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"attendance_date" DATE NOT NULL ENABLE, 
	"ward_id" VARCHAR2(36), 
	"office_id" VARCHAR2(36), 
	"assignment_id" VARCHAR2(36), 
	"shift_type" VARCHAR2(20), 
	"status" VARCHAR2(20) DEFAULT 'ABSENT' NOT NULL ENABLE, 
	"is_late" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"late_minutes" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"worked_minutes" NUMBER(10,0), 
	"checkin_client_uuid" VARCHAR2(36), 
	"checkin_at" TIMESTAMP (6), 
	"checkin_lat" NUMBER(10,7), 
	"checkin_lng" NUMBER(10,7), 
	"checkin_accuracy_m" NUMBER(8,2), 
	"checkin_in_geofence" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"checkin_distance_m" NUMBER(8,2), 
	"checkin_is_mocked" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"checkin_challenge_id" VARCHAR2(36), 
	"checkin_face_score" NUMBER(5,4), 
	"checkin_face_passed" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"checkin_mode" VARCHAR2(20), 
	"checkin_marked_by_id" VARCHAR2(36), 
	"checkout_client_uuid" VARCHAR2(36), 
	"checkout_at" TIMESTAMP (6), 
	"checkout_lat" NUMBER(10,7), 
	"checkout_lng" NUMBER(10,7), 
	"checkout_accuracy_m" NUMBER(8,2), 
	"checkout_in_geofence" NUMBER(1,0), 
	"checkout_type" VARCHAR2(30), 
	"checkout_mode" VARCHAR2(20), 
	"checkout_marked_by_id" VARCHAR2(36), 
	"is_suspicious" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"notes" NVARCHAR2(500), 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_attendance_status" CHECK ("status" IN ('PRESENT', 'ABSENT', 'LATE', 'HALF_DAY', 'HOLIDAY_OFF', 'ON_LEAVE', 'REGULARIZED')) ENABLE, 
	 CONSTRAINT "ck_attendance_shift_type" CHECK ("shift_type" IS NULL OR "shift_type" IN ('MORNING', 'EVENING', 'NIGHT', 'GENERAL_OFFICE')) ENABLE, 
	 CONSTRAINT "ck_attendance_checkin_mode" CHECK ("checkin_mode" IS NULL OR "checkin_mode" IN ('SELF', 'INSPECTOR_PROXY', 'ADMIN_PROXY')) ENABLE, 
	 CONSTRAINT "ck_attendance_checkout_mode" CHECK ("checkout_mode" IS NULL OR "checkout_mode" IN ('SELF', 'INSPECTOR_PROXY', 'ADMIN_PROXY')) ENABLE, 
	 CONSTRAINT "ck_attendance_checkout_type" CHECK ("checkout_type" IS NULL OR "checkout_type" IN ('MANUAL', 'AUTO_GPS_LAST_SEEN', 'AUTO_OFFICE_SCHEDULED', 'SUPERVISOR_OVERRIDE')) ENABLE, 
	 CONSTRAINT "ck_attendance_late_minutes" CHECK ("late_minutes" >= 0) ENABLE, 
	 CONSTRAINT "ck_attendance_checkout_order" CHECK ("checkout_at" IS NULL OR ("checkin_at" IS NOT NULL AND "checkout_at" >= "checkin_at")) ENABLE, 
	 CONSTRAINT "ck_attendance_place" CHECK ("ward_id" IS NULL OR "office_id" IS NULL) ENABLE, 
	 CONSTRAINT "ck_attendance_bools" CHECK ("is_late" IN (0, 1) AND "is_suspicious" IN (0, 1)) ENABLE, 
	 CONSTRAINT "ck_attendance_checkin_bools" CHECK ("checkin_in_geofence" IN (0, 1) AND "checkin_is_mocked" IN (0, 1) AND "checkin_face_passed" IN (0, 1)) ENABLE, 
	 CONSTRAINT "PK_e78c28cf950bd06d614ae09f26b" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_attendance_staff_date" UNIQUE ("staff_id", "attendance_date")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_attendance_checkin_uuid" UNIQUE ("checkin_client_uuid")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_attendance_checkout_uuid" UNIQUE ("checkout_client_uuid")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "audit_log" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"occurred_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"actor_id" VARCHAR2(36), 
	"actor_role" VARCHAR2(20), 
	"action" VARCHAR2(60) NOT NULL ENABLE, 
	"entity_type" VARCHAR2(40) NOT NULL ENABLE, 
	"entity_id" VARCHAR2(36), 
	"request_id" VARCHAR2(64), 
	"ip" VARCHAR2(45), 
	"details_json" CLOB, 
	 CONSTRAINT "PK_07fefa57f7f5ab8fc3f52b3ed0b" PRIMARY KEY ("id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "auth_otps" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"phone" VARCHAR2(10) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"code_hash" VARCHAR2(64) NOT NULL ENABLE, 
	"expires_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"attempts" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"consumed_at" TIMESTAMP (6), 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "PK_b486cc6a733e8caa0e8f1bd0ca2" PRIMARY KEY ("id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "auth_sessions" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"refresh_hash" VARCHAR2(64) NOT NULL ENABLE, 
	"method" VARCHAR2(10) NOT NULL ENABLE, 
	"device_id" VARCHAR2(100), 
	"user_agent" NVARCHAR2(200), 
	"ip" VARCHAR2(45), 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"last_refreshed_at" TIMESTAMP (6), 
	"expires_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"revoked_at" TIMESTAMP (6), 
	"revoke_reason" VARCHAR2(20), 
	 CONSTRAINT "ck_auth_sessions_method" CHECK ("method" IN ('OTP', 'PASSWORD', 'TEST')) ENABLE, 
	 CONSTRAINT "PK_641507381f32580e8479efc36cd" PRIMARY KEY ("id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "citizen_complaints" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"tracking_id" VARCHAR2(20) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36), 
	"citizen_name" NVARCHAR2(100), 
	"citizen_phone" VARCHAR2(10), 
	"ward_id" VARCHAR2(36), 
	"category" VARCHAR2(20) NOT NULL ENABLE, 
	"description" NVARCHAR2(1000) NOT NULL ENABLE, 
	"photo_key" VARCHAR2(100), 
	"lat" NUMBER(10,7), 
	"lng" NUMBER(10,7), 
	"status" VARCHAR2(20) DEFAULT 'RECEIVED' NOT NULL ENABLE, 
	"resolved_at" TIMESTAMP (6), 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"accuracy_m" NUMBER(8,2), 
	 CONSTRAINT "ck_complaints_category" CHECK ("category" IN ('GARBAGE', 'DRAIN', 'ROAD', 'WATER', 'TREE', 'STRAY_ANIMAL', 'OTHER')) ENABLE, 
	 CONSTRAINT "ck_complaints_status" CHECK ("status" IN ('RECEIVED', 'ASSIGNED', 'IN_PROGRESS', 'RESOLVED', 'CLOSED', 'REJECTED')) ENABLE, 
	 CONSTRAINT "PK_0a6921c47797ffafa7a3e1929d6" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_complaints_client_uuid" UNIQUE ("client_uuid")
  USING INDEX  ENABLE, 
	 CONSTRAINT "UQ_2709358b3018d2780e41381695a" UNIQUE ("tracking_id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "conversation_participants" 
   (	"conversation_id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"is_active" NUMBER(1,0) DEFAULT 1 NOT NULL ENABLE, 
	"joined_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"left_at" TIMESTAMP (6), 
	"last_read_at" TIMESTAMP (6), 
	 CONSTRAINT "ck_participants_is_active" CHECK ("is_active" IN (0, 1)) ENABLE, 
	 CONSTRAINT "PK_799e61238a21246f575fe6b1ec7" PRIMARY KEY ("conversation_id", "staff_id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "conversations" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"conversation_key" VARCHAR2(80), 
	"conv_type" VARCHAR2(20) NOT NULL ENABLE, 
	"title" NVARCHAR2(150), 
	"ward_id" VARCHAR2(36), 
	"inspector_id" VARCHAR2(36), 
	"shift_date" DATE, 
	"is_archived" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"created_by_id" VARCHAR2(36), 
	"last_message_at" TIMESTAMP (6), 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"deleted_at" TIMESTAMP (6), 
	 CONSTRAINT "ck_conversations_type" CHECK ("conv_type" IN ('DIRECT', 'SQUAD_TEAM', 'WARD_BROADCAST', 'CITY_BROADCAST')) ENABLE, 
	 CONSTRAINT "ck_conversations_is_archived" CHECK ("is_archived" IN (0, 1)) ENABLE, 
	 CONSTRAINT "ck_conversations_squad" CHECK ("conv_type" <> 'SQUAD_TEAM' OR ("inspector_id" IS NOT NULL AND "shift_date" IS NOT NULL)) ENABLE, 
	 CONSTRAINT "ck_conversations_ward" CHECK ("conv_type" <> 'WARD_BROADCAST' OR "ward_id" IS NOT NULL) ENABLE, 
	 CONSTRAINT "PK_ee34f4f7ced4ec8681f26bf04ef" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_conversations_key" UNIQUE ("conversation_key")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "corporation_offices" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"code" VARCHAR2(20) NOT NULL ENABLE, 
	"name" NVARCHAR2(100) NOT NULL ENABLE, 
	"name_mr" NVARCHAR2(100) NOT NULL ENABLE, 
	"zone" VARCHAR2(20) NOT NULL ENABLE, 
	"premises_geojson" CLOB NOT NULL ENABLE, 
	"buffer_meters" NUMBER(10,0) DEFAULT 100 NOT NULL ENABLE, 
	"is_active" NUMBER(1,0) DEFAULT 1 NOT NULL ENABLE, 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_offices_zone" CHECK ("zone" IN ('SANGLI', 'MIRAJ', 'KUPWAD')) ENABLE, 
	 CONSTRAINT "ck_offices_is_active" CHECK ("is_active" IN (0, 1)) ENABLE, 
	 CONSTRAINT "ck_offices_buffer" CHECK ("buffer_meters" BETWEEN 0 AND 300) ENABLE, 
	 CONSTRAINT "PK_6555dd44917f1ce22baa6558002" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "UQ_b6f2c9ba45e2e99855b01c5aa1d" UNIQUE ("code")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "daily_assignments" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36), 
	"shift_date" DATE NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_role" VARCHAR2(20) NOT NULL ENABLE, 
	"ward_id" VARCHAR2(36) NOT NULL ENABLE, 
	"ward_inspector_id" VARCHAR2(36) NOT NULL ENABLE, 
	"inspector_id" VARCHAR2(36) NOT NULL ENABLE, 
	"assignment_mode" VARCHAR2(30) NOT NULL ENABLE, 
	"is_approved" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"approved_by_id" VARCHAR2(36), 
	"approved_at" TIMESTAMP (6), 
	"assigned_by_id" VARCHAR2(36), 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_daily_asg_role" CHECK ("staff_role" IN ('INSPECTOR', 'WORKER')) ENABLE, 
	 CONSTRAINT "ck_daily_asg_mode" CHECK ("assignment_mode" IN ('STANDING_ROSTER', 'ADMIN_ASSIGNED', 'WARD_INSPECTOR_ASSIGNED', 'INSPECTOR_SELF_PICK', 'WORKER_SELF_JOIN')) ENABLE, 
	 CONSTRAINT "ck_daily_asg_inspector" CHECK (("staff_role" = 'INSPECTOR' AND "inspector_id" = "staff_id") OR ("staff_role" = 'WORKER' AND "inspector_id" <> "staff_id")) ENABLE, 
	 CONSTRAINT "ck_daily_asg_is_approved" CHECK ("is_approved" IN (0, 1)) ENABLE, 
	 CONSTRAINT "ck_daily_asg_approved_at" CHECK ("is_approved" = 0 OR "approved_at" IS NOT NULL) ENABLE, 
	 CONSTRAINT "PK_5202a847f9e475b50635e342a0a" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_daily_asg_date_staff" UNIQUE ("shift_date", "staff_id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_daily_asg_client_uuid" UNIQUE ("client_uuid")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "face_templates" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"model_name" VARCHAR2(40) NOT NULL ENABLE, 
	"embedding" VARCHAR2(4000) NOT NULL ENABLE, 
	"created_by_id" VARCHAR2(36) NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "PK_0a675b50a38affc9583291e69e5" PRIMARY KEY ("id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "holidays" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"holiday_date" DATE NOT NULL ENABLE, 
	"name" NVARCHAR2(100) NOT NULL ENABLE, 
	"name_mr" NVARCHAR2(100), 
	"holiday_type" VARCHAR2(20) DEFAULT 'GAZETTE' NOT NULL ENABLE, 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_holidays_type" CHECK ("holiday_type" IN ('GAZETTE', 'OPTIONAL')) ENABLE, 
	 CONSTRAINT "PK_3646bdd4c3817d954d830881dfe" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "UQ_f274f2003325dd6a0bc9d660a05" UNIQUE ("holiday_date")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "job_locks" 
   (	"job_name" VARCHAR2(50) NOT NULL ENABLE, 
	"locked_by" VARCHAR2(100), 
	"locked_until" TIMESTAMP (6), 
	"last_run_key" VARCHAR2(30), 
	"last_started_at" TIMESTAMP (6), 
	"last_finished_at" TIMESTAMP (6), 
	"last_status" VARCHAR2(10), 
	"last_result" NVARCHAR2(500), 
	 CONSTRAINT "ck_job_locks_status" CHECK ("last_status" IS NULL OR "last_status" IN ('RUNNING', 'OK', 'FAILED')) ENABLE, 
	 CONSTRAINT "PK_28dd818a614f25d49fe3030b35f" PRIMARY KEY ("job_name")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "leave_requests" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36), 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"leave_type" VARCHAR2(20) NOT NULL ENABLE, 
	"from_date" DATE NOT NULL ENABLE, 
	"to_date" DATE NOT NULL ENABLE, 
	"days_count" NUMBER(10,0) NOT NULL ENABLE, 
	"reason" NVARCHAR2(500), 
	"status" VARCHAR2(20) DEFAULT 'PENDING' NOT NULL ENABLE, 
	"reviewed_by_id" VARCHAR2(36), 
	"reviewed_at" TIMESTAMP (6), 
	"review_note" NVARCHAR2(500), 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_leave_type" CHECK ("leave_type" IN ('CASUAL', 'SICK', 'EARNED', 'WEEKLY_OFF')) ENABLE, 
	 CONSTRAINT "ck_leave_status" CHECK ("status" IN ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED')) ENABLE, 
	 CONSTRAINT "ck_leave_dates" CHECK ("to_date" >= "from_date") ENABLE, 
	 CONSTRAINT "ck_leave_days" CHECK ("days_count" > 0) ENABLE, 
	 CONSTRAINT "ck_leave_reviewed" CHECK ("status" IN ('PENDING', 'CANCELLED') OR "reviewed_by_id" IS NOT NULL) ENABLE, 
	 CONSTRAINT "PK_d3abcf9a16cef1450129e06fa9f" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_leave_client_uuid" UNIQUE ("client_uuid")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "liveness_challenges" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"subject_id" VARCHAR2(36) NOT NULL ENABLE, 
	"issued_to_id" VARCHAR2(36) NOT NULL ENABLE, 
	"actions" VARCHAR2(60) NOT NULL ENABLE, 
	"issued_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"expires_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"used_at" TIMESTAMP (6), 
	 CONSTRAINT "ck_liveness_expiry" CHECK ("expires_at" > "issued_at") ENABLE, 
	 CONSTRAINT "PK_c42a84baaecb368df713176b189" PRIMARY KEY ("id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "location_pings" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"attendance_id" VARCHAR2(36), 
	"lat" NUMBER(10,7) NOT NULL ENABLE, 
	"lng" NUMBER(10,7) NOT NULL ENABLE, 
	"accuracy_m" NUMBER(8,2), 
	"battery_pct" NUMBER(10,0), 
	"in_ward" NUMBER(1,0), 
	"is_mocked" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"is_stationary" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"from_offline" NUMBER(1,0) DEFAULT 0 NOT NULL ENABLE, 
	"recorded_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"received_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_pings_battery" CHECK ("battery_pct" IS NULL OR "battery_pct" BETWEEN 0 AND 100) ENABLE, 
	 CONSTRAINT "ck_pings_bools" CHECK ("is_mocked" IN (0, 1) AND "is_stationary" IN (0, 1) AND "from_offline" IN (0, 1)) ENABLE, 
	 CONSTRAINT "PK_b666c5c0408c8bd318811640532" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_pings_client_uuid" UNIQUE ("client_uuid")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "messages" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36), 
	"conversation_id" VARCHAR2(36) NOT NULL ENABLE, 
	"sender_id" VARCHAR2(36) NOT NULL ENABLE, 
	"msg_type" VARCHAR2(10) DEFAULT 'TEXT' NOT NULL ENABLE, 
	"body" NVARCHAR2(2000), 
	"storage_key" VARCHAR2(100), 
	"mime_type" VARCHAR2(50), 
	"size_bytes" NUMBER(10,0), 
	"duration_sec" NUMBER(10,0), 
	"lat" NUMBER(10,7), 
	"lng" NUMBER(10,7), 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"deleted_at" TIMESTAMP (6), 
	"accuracy_m" NUMBER(8,2), 
	 CONSTRAINT "ck_messages_type" CHECK ("msg_type" IN ('TEXT', 'VOICE', 'IMAGE', 'LOCATION')) ENABLE, 
	 CONSTRAINT "ck_messages_payload" CHECK (("msg_type" = 'TEXT' AND "body" IS NOT NULL) OR ("msg_type" IN ('VOICE', 'IMAGE') AND "storage_key" IS NOT NULL) OR ("msg_type" = 'LOCATION' AND "lat" IS NOT NULL AND "lng" IS NOT NULL)) ENABLE, 
	 CONSTRAINT "ck_messages_sizes" CHECK (("size_bytes" IS NULL OR "size_bytes" >= 0) AND ("duration_sec" IS NULL OR "duration_sec" >= 0)) ENABLE, 
	 CONSTRAINT "PK_18325f38ae6de43878487eff986" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_messages_client_uuid" UNIQUE ("client_uuid")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "notifications" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"kind" VARCHAR2(20) NOT NULL ENABLE, 
	"priority" VARCHAR2(10) NOT NULL ENABLE, 
	"title" NVARCHAR2(150) NOT NULL ENABLE, 
	"title_mr" NVARCHAR2(150), 
	"body" NVARCHAR2(500), 
	"body_mr" NVARCHAR2(500), 
	"ref_type" VARCHAR2(20), 
	"ref_id" VARCHAR2(36), 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"read_at" TIMESTAMP (6), 
	 CONSTRAINT "ck_notif_kind" CHECK ("kind" IN ('SPOT_CHECK', 'ALERT', 'TASK', 'CHAT', 'REQUEST', 'SYSTEM')) ENABLE, 
	 CONSTRAINT "ck_notif_priority" CHECK ("priority" IN ('HIGH', 'NORMAL')) ENABLE, 
	 CONSTRAINT "PK_6a72c3c0f683f6462415e653c3a" PRIMARY KEY ("id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "privacy_consents" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"notice_version" NUMBER(10,0) NOT NULL ENABLE, 
	"decision" VARCHAR2(10) NOT NULL ENABLE, 
	"method" VARCHAR2(10) NOT NULL ENABLE, 
	"language" VARCHAR2(2) NOT NULL ENABLE, 
	"paper_ref" NVARCHAR2(60), 
	"recorded_by_id" VARCHAR2(36) NOT NULL ENABLE, 
	"decided_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_privacy_consents_decision" CHECK ("decision" IN ('ACCEPTED', 'DECLINED', 'WITHDRAWN')) ENABLE, 
	 CONSTRAINT "ck_privacy_consents_method" CHECK ("method" IN ('APP', 'PAPER')) ENABLE, 
	 CONSTRAINT "PK_502e1c7487d91663dec93ef9170" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_privacy_consents_client" UNIQUE ("client_uuid")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "push_tokens" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"token" VARCHAR2(255) NOT NULL ENABLE, 
	"platform" VARCHAR2(10) NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"last_seen_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_push_platform" CHECK ("platform" IN ('ANDROID', 'IOS')) ENABLE, 
	 CONSTRAINT "PK_32734e87f299c29ca3878861f4f" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_push_tokens_token" UNIQUE ("token")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "regularization_requests" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36), 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"attendance_date" DATE NOT NULL ENABLE, 
	"reason_type" VARCHAR2(30) NOT NULL ENABLE, 
	"explanation" NVARCHAR2(1000) NOT NULL ENABLE, 
	"status" VARCHAR2(20) DEFAULT 'PENDING' NOT NULL ENABLE, 
	"reviewed_by_id" VARCHAR2(36), 
	"reviewed_at" TIMESTAMP (6), 
	"review_note" NVARCHAR2(500), 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"escalated_at" TIMESTAMP (6), 
	 CONSTRAINT "ck_regularize_status" CHECK ("status" IN ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED')) ENABLE, 
	 CONSTRAINT "ck_regularize_reviewed" CHECK ("status" IN ('PENDING', 'CANCELLED') OR "reviewed_by_id" IS NOT NULL) ENABLE, 
	 CONSTRAINT "PK_a21cb61429458320cfa4868998c" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_regularize_client_uuid" UNIQUE ("client_uuid")
  USING INDEX  ENABLE, 
	 CONSTRAINT "ck_regularize_reason" CHECK ("reason_type" IN ('BATTERY_DEAD', 'APP_CRASH', 'FIELD_RESCUE_DUTY', 'OUT_OF_NETWORK', 'OTHER', 'FACE_NOT_MATCHED', 'GPS_FAILED')) ENABLE
   ) ;

CREATE TABLE "route_summaries" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"summary_date" DATE NOT NULL ENABLE, 
	"attendance_id" VARCHAR2(36), 
	"ward_id" VARCHAR2(36), 
	"ping_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"distance_m" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"first_ping_at" TIMESTAMP (6), 
	"last_ping_at" TIMESTAMP (6), 
	"in_ward_pings" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"out_ward_pings" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"stationary_pings" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"mocked_pings" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"offline_pings" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"max_gap_minutes" NUMBER(10,0), 
	"tamper_events" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"computed_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_route_counts" CHECK ("ping_count" >= 0 AND "distance_m" >= 0 AND "in_ward_pings" + "out_ward_pings" <= "ping_count" AND "stationary_pings" <= "ping_count" AND "mocked_pings" <= "ping_count" AND "offline_pings" <= "ping_count") ENABLE, 
	 CONSTRAINT "PK_c58e99697b62aea9cc48516f152" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_route_staff_date" UNIQUE ("staff_id", "summary_date")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "shifts" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"shift_date" DATE NOT NULL ENABLE, 
	"shift_type" VARCHAR2(20) NOT NULL ENABLE, 
	"start_time" VARCHAR2(5) NOT NULL ENABLE, 
	"end_time" VARCHAR2(5) NOT NULL ENABLE, 
	"created_by_id" VARCHAR2(36), 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_shifts_type" CHECK ("shift_type" IN ('MORNING', 'EVENING', 'NIGHT', 'GENERAL_OFFICE')) ENABLE, 
	 CONSTRAINT "ck_shifts_start_fmt" CHECK ("start_time" LIKE '__:__') ENABLE, 
	 CONSTRAINT "ck_shifts_end_fmt" CHECK ("end_time" LIKE '__:__') ENABLE, 
	 CONSTRAINT "ck_shifts_times_differ" CHECK ("start_time" <> "end_time") ENABLE, 
	 CONSTRAINT "PK_84d692e367e4d6cdf045828768c" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_shifts_staff_date" UNIQUE ("staff_id", "shift_date")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "spot_checks" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"ward_id" VARCHAR2(36), 
	"shift_date" DATE NOT NULL ENABLE, 
	"trigger_type" VARCHAR2(20) NOT NULL ENABLE, 
	"initiated_by_id" VARCHAR2(36), 
	"reason" NVARCHAR2(500), 
	"status" VARCHAR2(20) DEFAULT 'SCHEDULED' NOT NULL ENABLE, 
	"scheduled_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"notified_at" TIMESTAMP (6), 
	"due_at" TIMESTAMP (6), 
	"snooze_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"response_client_uuid" VARCHAR2(36), 
	"responded_at" TIMESTAMP (6), 
	"response_lat" NUMBER(10,7), 
	"response_lng" NUMBER(10,7), 
	"response_accuracy_m" NUMBER(8,2), 
	"response_in_geofence" NUMBER(1,0), 
	"face_score" NUMBER(5,4), 
	"escalated_at" TIMESTAMP (6), 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_spot_trigger" CHECK ("trigger_type" IN ('RANDOM', 'SENIOR_MANUAL')) ENABLE, 
	 CONSTRAINT "ck_spot_status" CHECK ("status" IN ('SCHEDULED', 'NOTIFIED', 'SNOOZED', 'VERIFIED', 'MISSED', 'FACE_MISMATCH', 'OUT_OF_GEOFENCE', 'UNREACHABLE', 'CANCELLED')) ENABLE, 
	 CONSTRAINT "ck_spot_snooze" CHECK ("snooze_count" BETWEEN 0 AND 1) ENABLE, 
	 CONSTRAINT "ck_spot_initiator" CHECK ("trigger_type" = 'RANDOM' OR "initiated_by_id" IS NOT NULL) ENABLE, 
	 CONSTRAINT "PK_947f4b110132b3eee3ef39df1d1" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_spot_response_uuid" UNIQUE ("response_client_uuid")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "staff" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"employee_code" VARCHAR2(20) NOT NULL ENABLE, 
	"full_name" NVARCHAR2(100) NOT NULL ENABLE, 
	"full_name_mr" NVARCHAR2(100), 
	"phone" VARCHAR2(10) NOT NULL ENABLE, 
	"role" VARCHAR2(20) NOT NULL ENABLE, 
	"home_ward_id" VARCHAR2(36), 
	"office_id" VARCHAR2(36), 
	"reports_to_id" VARCHAR2(36), 
	"department" NVARCHAR2(100), 
	"shift_start" VARCHAR2(5) NOT NULL ENABLE, 
	"shift_end" VARCHAR2(5) NOT NULL ENABLE, 
	"password_hash" VARCHAR2(100), 
	"is_active" NUMBER(1,0) DEFAULT 1 NOT NULL ENABLE, 
	"deactivated_at" TIMESTAMP (6), 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"failed_logins" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"locked_until" TIMESTAMP (6), 
	 CONSTRAINT "ck_staff_role" CHECK ("role" IN ('ADMIN', 'WARD_INSPECTOR', 'INSPECTOR', 'WORKER', 'OFFICE_STAFF')) ENABLE, 
	 CONSTRAINT "ck_staff_is_active" CHECK ("is_active" IN (0, 1)) ENABLE, 
	 CONSTRAINT "PK_e4ee98bb552756c180aec1e854a" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "UQ_a5ee449a2d4add916aa5c44611a" UNIQUE ("employee_code")
  USING INDEX  ENABLE, 
	 CONSTRAINT "UQ_4d4956f0d921cf205e2c34e130b" UNIQUE ("phone")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "standing_rosters" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"ward_id" VARCHAR2(36) NOT NULL ENABLE, 
	"ward_inspector_id" VARCHAR2(36) NOT NULL ENABLE, 
	"inspector_id" VARCHAR2(36) NOT NULL ENABLE, 
	"worker_id" VARCHAR2(36) NOT NULL ENABLE, 
	"is_active" NUMBER(1,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_by_id" VARCHAR2(36), 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_rosters_is_active" CHECK ("is_active" IN (0, 1)) ENABLE, 
	 CONSTRAINT "ck_rosters_distinct" CHECK ("worker_id" <> "inspector_id") ENABLE, 
	 CONSTRAINT "PK_d5c1b90369e0ef4d3b61652640c" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "UQ_3e2af900bac737033981180d682" UNIQUE ("worker_id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "tamper_events" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36), 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"event_type" VARCHAR2(30) NOT NULL ENABLE, 
	"source" VARCHAR2(10) NOT NULL ENABLE, 
	"started_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"resolved_at" TIMESTAMP (6), 
	"last_lat" NUMBER(10,7), 
	"last_lng" NUMBER(10,7), 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"last_accuracy_m" NUMBER(8,2), 
	 CONSTRAINT "ck_tamper_event_type" CHECK ("event_type" IN ('GPS_DISABLED', 'PERMISSION_REVOKED', 'AIRPLANE_MODE', 'DATA_DISABLED', 'DEVICE_OFFLINE', 'MOCK_LOCATION', 'SILENT_GAP')) ENABLE, 
	 CONSTRAINT "ck_tamper_source" CHECK ("source" IN ('DEVICE', 'SERVER')) ENABLE, 
	 CONSTRAINT "ck_tamper_order" CHECK ("resolved_at" IS NULL OR "resolved_at" >= "started_at") ENABLE, 
	 CONSTRAINT "PK_951eecae3b523a0adf5b7484135" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_tamper_client_uuid" UNIQUE ("client_uuid")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "task_updates" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36), 
	"task_id" VARCHAR2(36) NOT NULL ENABLE, 
	"staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"from_status" VARCHAR2(20) NOT NULL ENABLE, 
	"to_status" VARCHAR2(20) NOT NULL ENABLE, 
	"note" NVARCHAR2(1000), 
	"photo_key" VARCHAR2(100), 
	"lat" NUMBER(10,7), 
	"lng" NUMBER(10,7), 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"accuracy_m" NUMBER(8,2), 
	 CONSTRAINT "PK_728ca21067b8f88bca4fb0a71dd" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_task_updates_client_uuid" UNIQUE ("client_uuid")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "tasks" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"title" NVARCHAR2(200) NOT NULL ENABLE, 
	"title_mr" NVARCHAR2(200), 
	"description" NVARCHAR2(1000), 
	"priority" VARCHAR2(10) DEFAULT 'NORMAL' NOT NULL ENABLE, 
	"status" VARCHAR2(20) DEFAULT 'OPEN' NOT NULL ENABLE, 
	"ward_id" VARCHAR2(36), 
	"assigned_to_id" VARCHAR2(36), 
	"created_by_id" VARCHAR2(36) NOT NULL ENABLE, 
	"complaint_id" VARCHAR2(36), 
	"location_lat" NUMBER(10,7), 
	"location_lng" NUMBER(10,7), 
	"location_label" NVARCHAR2(200), 
	"due_at" TIMESTAMP (6), 
	"started_at" TIMESTAMP (6), 
	"submitted_at" TIMESTAMP (6), 
	"closed_at" TIMESTAMP (6), 
	"before_photo_key" VARCHAR2(100), 
	"after_photo_key" VARCHAR2(100), 
	"completion_note" NVARCHAR2(1000), 
	"rejection_reason" NVARCHAR2(500), 
	"rejection_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_tasks_priority" CHECK ("priority" IN ('URGENT', 'NORMAL', 'LOW')) ENABLE, 
	 CONSTRAINT "ck_tasks_status" CHECK ("status" IN ('OPEN', 'IN_PROGRESS', 'SUBMITTED', 'APPROVED', 'REJECTED', 'ESCALATED', 'CLOSED')) ENABLE, 
	 CONSTRAINT "ck_tasks_rejection_count" CHECK ("rejection_count" >= 0) ENABLE, 
	 CONSTRAINT "PK_8d12ff38fcc62aaba2cab748772" PRIMARY KEY ("id")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "uploads" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"client_uuid" VARCHAR2(36) NOT NULL ENABLE, 
	"owner_staff_id" VARCHAR2(36) NOT NULL ENABLE, 
	"kind" VARCHAR2(20) NOT NULL ENABLE, 
	"content_type" VARCHAR2(30) NOT NULL ENABLE, 
	"size_bytes" NUMBER(10,0) NOT NULL ENABLE, 
	"sha256" VARCHAR2(64) NOT NULL ENABLE, 
	"storage_path" VARCHAR2(200) NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_uploads_size" CHECK ("size_bytes" > 0) ENABLE, 
	 CONSTRAINT "PK_d1781d1eedd7459314f60f39bd3" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_uploads_client_uuid" UNIQUE ("client_uuid")
  USING INDEX  ENABLE, 
	 CONSTRAINT "ck_uploads_kind" CHECK ("kind" IN ('TASK_PHOTO', 'VOICE_NOTE')) ENABLE
   ) ;

CREATE TABLE "ward_daily_summaries" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"ward_id" VARCHAR2(36) NOT NULL ENABLE, 
	"summary_date" DATE NOT NULL ENABLE, 
	"assigned_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"present_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"late_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"half_day_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"absent_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"on_leave_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"proxy_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"auto_checkout_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"suspicious_count" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"distance_m" NUMBER(10,0) DEFAULT 0 NOT NULL ENABLE, 
	"computed_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_ward_summary_counts" CHECK ("assigned_count" >= 0 AND "present_count" >= 0 AND "absent_count" >= 0 AND "late_count" <= "present_count" AND "half_day_count" <= "present_count") ENABLE, 
	 CONSTRAINT "PK_9bad87ea3a5705fada94cd8a3ff" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "uq_ward_summary_date" UNIQUE ("ward_id", "summary_date")
  USING INDEX  ENABLE
   ) ;

CREATE TABLE "wards" 
   (	"id" VARCHAR2(36) NOT NULL ENABLE, 
	"code" VARCHAR2(20) NOT NULL ENABLE, 
	"name" NVARCHAR2(100) NOT NULL ENABLE, 
	"name_mr" NVARCHAR2(100) NOT NULL ENABLE, 
	"zone" VARCHAR2(20) NOT NULL ENABLE, 
	"boundary_geojson" CLOB NOT NULL ENABLE, 
	"is_active" NUMBER(1,0) DEFAULT 1 NOT NULL ENABLE, 
	"version" NUMBER(10,0) DEFAULT 1 NOT NULL ENABLE, 
	"created_at" TIMESTAMP (6) NOT NULL ENABLE, 
	"updated_at" TIMESTAMP (6) NOT NULL ENABLE, 
	 CONSTRAINT "ck_wards_zone" CHECK ("zone" IN ('SANGLI', 'MIRAJ', 'KUPWAD')) ENABLE, 
	 CONSTRAINT "ck_wards_is_active" CHECK ("is_active" IN (0, 1)) ENABLE, 
	 CONSTRAINT "PK_f67afa72e02ac056570c0dde279" PRIMARY KEY ("id")
  USING INDEX  ENABLE, 
	 CONSTRAINT "UQ_24f16d2207b1dcb6ce07d81d20f" UNIQUE ("code")
  USING INDEX  ENABLE
   ) ;

CREATE INDEX "ix_alerts_open_time" ON "alerts" ("is_resolved", "triggered_at") 
  ;

CREATE INDEX "ix_alerts_staff_time" ON "alerts" ("staff_id", "triggered_at") 
  ;

CREATE INDEX "ix_alerts_ward_open" ON "alerts" ("ward_id", "is_resolved", "triggered_at") 
  ;

CREATE INDEX "ix_attendance_date_office" ON "attendance_logs" ("attendance_date", "office_id") 
  ;

CREATE INDEX "ix_attendance_date_status" ON "attendance_logs" ("attendance_date", "status") 
  ;

CREATE INDEX "ix_attendance_date_ward" ON "attendance_logs" ("attendance_date", "ward_id") 
  ;

CREATE INDEX "ix_audit_actor_time" ON "audit_log" ("actor_id", "occurred_at") 
  ;

CREATE INDEX "ix_audit_entity" ON "audit_log" ("entity_type", "entity_id") 
  ;

CREATE INDEX "ix_audit_time" ON "audit_log" ("occurred_at") 
  ;

CREATE INDEX "ix_auth_otps_phone_created" ON "auth_otps" ("phone", "created_at") 
  ;

CREATE INDEX "ix_auth_otps_staff" ON "auth_otps" ("staff_id") 
  ;

CREATE INDEX "ix_auth_sessions_staff" ON "auth_sessions" ("staff_id") 
  ;

CREATE INDEX "ix_complaints_created" ON "citizen_complaints" ("created_at") 
  ;

CREATE INDEX "ix_complaints_ward_status" ON "citizen_complaints" ("ward_id", "status") 
  ;

CREATE INDEX "ix_conversations_type_date" ON "conversations" ("conv_type", "shift_date") 
  ;

CREATE INDEX "ix_conversations_ward" ON "conversations" ("ward_id") 
  ;

CREATE INDEX "ix_daily_asg_date_inspector" ON "daily_assignments" ("shift_date", "inspector_id") 
  ;

CREATE INDEX "ix_daily_asg_date_ward" ON "daily_assignments" ("shift_date", "ward_id") 
  ;

CREATE INDEX "ix_face_templates_staff" ON "face_templates" ("staff_id", "model_name") 
  ;

CREATE INDEX "ix_leave_staff_from" ON "leave_requests" ("staff_id", "from_date") 
  ;

CREATE INDEX "ix_leave_status" ON "leave_requests" ("status") 
  ;

CREATE INDEX "ix_liveness_expires" ON "liveness_challenges" ("expires_at") 
  ;

CREATE INDEX "ix_messages_conv_time" ON "messages" ("conversation_id", "created_at") 
  ;

CREATE INDEX "ix_messages_sender" ON "messages" ("sender_id") 
  ;

CREATE INDEX "ix_messages_type_time" ON "messages" ("msg_type", "created_at") 
  ;

CREATE INDEX "ix_notif_staff_time" ON "notifications" ("staff_id", "created_at") 
  ;

CREATE INDEX "ix_participants_staff_active" ON "conversation_participants" ("staff_id", "is_active") 
  ;

CREATE INDEX "ix_pings_recorded" ON "location_pings" ("recorded_at") 
  ;

CREATE INDEX "ix_pings_staff_time" ON "location_pings" ("staff_id", "recorded_at") 
  ;

CREATE INDEX "ix_privacy_consents_staff" ON "privacy_consents" ("staff_id", "decided_at") 
  ;

CREATE INDEX "ix_push_staff" ON "push_tokens" ("staff_id") 
  ;

CREATE INDEX "ix_regularize_staff_date" ON "regularization_requests" ("staff_id", "attendance_date") 
  ;

CREATE INDEX "ix_regularize_status" ON "regularization_requests" ("status") 
  ;

CREATE INDEX "ix_rosters_inspector" ON "standing_rosters" ("inspector_id") 
  ;

CREATE INDEX "ix_rosters_ward" ON "standing_rosters" ("ward_id") 
  ;

CREATE INDEX "ix_rosters_ward_inspector" ON "standing_rosters" ("ward_inspector_id") 
  ;

CREATE INDEX "ix_route_date_ward" ON "route_summaries" ("summary_date", "ward_id") 
  ;

CREATE INDEX "ix_shifts_date" ON "shifts" ("shift_date") 
  ;

CREATE INDEX "ix_spot_staff_date" ON "spot_checks" ("staff_id", "shift_date") 
  ;

CREATE INDEX "ix_spot_status_due" ON "spot_checks" ("status", "due_at") 
  ;

CREATE INDEX "ix_staff_home_ward" ON "staff" ("home_ward_id") 
  ;

CREATE INDEX "ix_staff_office" ON "staff" ("office_id") 
  ;

CREATE INDEX "ix_staff_reports_to" ON "staff" ("reports_to_id") 
  ;

CREATE INDEX "ix_staff_role" ON "staff" ("role") 
  ;

CREATE INDEX "ix_tamper_staff_started" ON "tamper_events" ("staff_id", "started_at") 
  ;

CREATE INDEX "ix_task_updates_task_time" ON "task_updates" ("task_id", "created_at") 
  ;

CREATE INDEX "ix_tasks_assignee_status" ON "tasks" ("assigned_to_id", "status") 
  ;

CREATE INDEX "ix_tasks_complaint" ON "tasks" ("complaint_id") 
  ;

CREATE INDEX "ix_tasks_status_due" ON "tasks" ("status", "due_at") 
  ;

CREATE INDEX "ix_tasks_ward_status" ON "tasks" ("ward_id", "status") 
  ;

CREATE INDEX "ix_uploads_owner_time" ON "uploads" ("owner_staff_id", "created_at") 
  ;

CREATE INDEX "ix_ward_summary_date" ON "ward_daily_summaries" ("summary_date") 
  ;

CREATE INDEX "ix_wards_zone" ON "wards" ("zone") 
  ;

ALTER TABLE "alerts" ADD CONSTRAINT "fk_alerts_resolved_by" FOREIGN KEY ("resolved_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "alerts" ADD CONSTRAINT "fk_alerts_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "alerts" ADD CONSTRAINT "fk_alerts_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "attendance_logs" ADD CONSTRAINT "fk_attendance_assignment" FOREIGN KEY ("assignment_id")
	  REFERENCES "daily_assignments" ("id") ENABLE;

ALTER TABLE "attendance_logs" ADD CONSTRAINT "fk_attendance_checkin_by" FOREIGN KEY ("checkin_marked_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "attendance_logs" ADD CONSTRAINT "fk_attendance_checkout_by" FOREIGN KEY ("checkout_marked_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "attendance_logs" ADD CONSTRAINT "fk_attendance_office" FOREIGN KEY ("office_id")
	  REFERENCES "corporation_offices" ("id") ENABLE;

ALTER TABLE "attendance_logs" ADD CONSTRAINT "fk_attendance_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "attendance_logs" ADD CONSTRAINT "fk_attendance_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "auth_otps" ADD CONSTRAINT "fk_auth_otps_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "auth_sessions" ADD CONSTRAINT "fk_auth_sessions_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "citizen_complaints" ADD CONSTRAINT "fk_complaints_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "conversations" ADD CONSTRAINT "fk_conversations_created_by" FOREIGN KEY ("created_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "conversations" ADD CONSTRAINT "fk_conversations_inspector" FOREIGN KEY ("inspector_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "conversations" ADD CONSTRAINT "fk_conversations_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "daily_assignments" ADD CONSTRAINT "fk_daily_asg_approved_by" FOREIGN KEY ("approved_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "daily_assignments" ADD CONSTRAINT "fk_daily_asg_assigned_by" FOREIGN KEY ("assigned_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "daily_assignments" ADD CONSTRAINT "fk_daily_asg_inspector" FOREIGN KEY ("inspector_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "daily_assignments" ADD CONSTRAINT "fk_daily_asg_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "daily_assignments" ADD CONSTRAINT "fk_daily_asg_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "daily_assignments" ADD CONSTRAINT "fk_daily_asg_ward_inspector" FOREIGN KEY ("ward_inspector_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "face_templates" ADD CONSTRAINT "fk_face_templates_creator" FOREIGN KEY ("created_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "face_templates" ADD CONSTRAINT "fk_face_templates_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "leave_requests" ADD CONSTRAINT "fk_leave_reviewed_by" FOREIGN KEY ("reviewed_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "leave_requests" ADD CONSTRAINT "fk_leave_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "liveness_challenges" ADD CONSTRAINT "fk_liveness_issued_to" FOREIGN KEY ("issued_to_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "liveness_challenges" ADD CONSTRAINT "fk_liveness_subject" FOREIGN KEY ("subject_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "messages" ADD CONSTRAINT "fk_messages_conversation" FOREIGN KEY ("conversation_id")
	  REFERENCES "conversations" ("id") ENABLE;

ALTER TABLE "messages" ADD CONSTRAINT "fk_messages_sender" FOREIGN KEY ("sender_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "notifications" ADD CONSTRAINT "fk_notif_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "conversation_participants" ADD CONSTRAINT "fk_participants_conversation" FOREIGN KEY ("conversation_id")
	  REFERENCES "conversations" ("id") ENABLE;

ALTER TABLE "conversation_participants" ADD CONSTRAINT "fk_participants_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "location_pings" ADD CONSTRAINT "fk_pings_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "privacy_consents" ADD CONSTRAINT "fk_privacy_consents_recorder" FOREIGN KEY ("recorded_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "privacy_consents" ADD CONSTRAINT "fk_privacy_consents_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "push_tokens" ADD CONSTRAINT "fk_push_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "regularization_requests" ADD CONSTRAINT "fk_regularize_reviewed_by" FOREIGN KEY ("reviewed_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "regularization_requests" ADD CONSTRAINT "fk_regularize_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "standing_rosters" ADD CONSTRAINT "fk_rosters_created_by" FOREIGN KEY ("created_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "standing_rosters" ADD CONSTRAINT "fk_rosters_inspector" FOREIGN KEY ("inspector_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "standing_rosters" ADD CONSTRAINT "fk_rosters_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "standing_rosters" ADD CONSTRAINT "fk_rosters_ward_inspector" FOREIGN KEY ("ward_inspector_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "standing_rosters" ADD CONSTRAINT "fk_rosters_worker" FOREIGN KEY ("worker_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "route_summaries" ADD CONSTRAINT "fk_route_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "route_summaries" ADD CONSTRAINT "fk_route_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "shifts" ADD CONSTRAINT "fk_shifts_created_by" FOREIGN KEY ("created_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "shifts" ADD CONSTRAINT "fk_shifts_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "spot_checks" ADD CONSTRAINT "fk_spot_initiated_by" FOREIGN KEY ("initiated_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "spot_checks" ADD CONSTRAINT "fk_spot_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "spot_checks" ADD CONSTRAINT "fk_spot_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "staff" ADD CONSTRAINT "fk_staff_home_ward" FOREIGN KEY ("home_ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "staff" ADD CONSTRAINT "fk_staff_office" FOREIGN KEY ("office_id")
	  REFERENCES "corporation_offices" ("id") ENABLE;

ALTER TABLE "staff" ADD CONSTRAINT "fk_staff_reports_to" FOREIGN KEY ("reports_to_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "tamper_events" ADD CONSTRAINT "fk_tamper_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "task_updates" ADD CONSTRAINT "fk_task_updates_staff" FOREIGN KEY ("staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "task_updates" ADD CONSTRAINT "fk_task_updates_task" FOREIGN KEY ("task_id")
	  REFERENCES "tasks" ("id") ENABLE;

ALTER TABLE "tasks" ADD CONSTRAINT "fk_tasks_assigned_to" FOREIGN KEY ("assigned_to_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "tasks" ADD CONSTRAINT "fk_tasks_complaint" FOREIGN KEY ("complaint_id")
	  REFERENCES "citizen_complaints" ("id") ENABLE;

ALTER TABLE "tasks" ADD CONSTRAINT "fk_tasks_created_by" FOREIGN KEY ("created_by_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "tasks" ADD CONSTRAINT "fk_tasks_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;

ALTER TABLE "uploads" ADD CONSTRAINT "fk_uploads_owner" FOREIGN KEY ("owner_staff_id")
	  REFERENCES "staff" ("id") ENABLE;

ALTER TABLE "ward_daily_summaries" ADD CONSTRAINT "fk_ward_summary_ward" FOREIGN KEY ("ward_id")
	  REFERENCES "wards" ("id") ENABLE;


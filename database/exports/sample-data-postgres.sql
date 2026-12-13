--
-- PostgreSQL database dump
--

\restrict CIge2F5RnOI2qhylkZB8Y80IeF3S8Nh9vzQdNlFr0tCrp4BpdTsklRupPqSOJSZ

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

--
-- Data for Name: corporation_offices; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.corporation_offices VALUES ('14a7dee6-96a3-4252-91e8-74ccf49c0094', 'HQ', 'SMKMC Head Office, Sangli', 'सांगली मिरज कुपवाड महानगरपालिका मुख्य कार्यालय', 'SANGLI', '{"type":"Polygon","coordinates":[[[74.5815,16.8524],[74.5825,16.8524],[74.5825,16.8534],[74.5815,16.8534],[74.5815,16.8524]]]}', 100, 1, 1, '2026-11-08 09:46:38.475', '2026-11-08 09:46:38.475');


--
-- Data for Name: wards; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.wards VALUES ('ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'W01', 'Prabhag 1', 'प्रभाग १', 'SANGLI', '{"type":"Polygon","coordinates":[[[74.56,16.84],[74.57000000000001,16.84],[74.57000000000001,16.85],[74.56,16.85],[74.56,16.84]]]}', 1, 1, '2026-11-08 09:46:38.495', '2026-11-08 09:46:38.495');
INSERT INTO public.wards VALUES ('9e133849-01f5-441f-929e-ad21a145ef72', 'W02', 'Prabhag 2', 'प्रभाग २', 'SANGLI', '{"type":"Polygon","coordinates":[[[74.57000000000001,16.84],[74.58000000000001,16.84],[74.58000000000001,16.85],[74.57000000000001,16.85],[74.57000000000001,16.84]]]}', 1, 1, '2026-11-08 09:46:38.735', '2026-11-08 09:46:38.735');
INSERT INTO public.wards VALUES ('af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'W03', 'Prabhag 3', 'प्रभाग ३', 'MIRAJ', '{"type":"Polygon","coordinates":[[[74.58,16.84],[74.59,16.84],[74.59,16.85],[74.58,16.85],[74.58,16.84]]]}', 1, 1, '2026-11-08 09:46:38.797', '2026-11-08 09:46:38.797');
INSERT INTO public.wards VALUES ('3d905e55-6ab0-455b-8596-80642db2d862', 'W04', 'Prabhag 4 (pilot)', 'प्रभाग ४ (पथदर्शी)', 'KUPWAD', '{"type":"Polygon","coordinates":[[[74.59,16.84],[74.60000000000001,16.84],[74.60000000000001,16.85],[74.59,16.85],[74.59,16.84]]]}', 1, 1, '2026-11-08 09:46:38.838', '2026-11-08 09:46:38.838');


--
-- Data for Name: staff; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.staff VALUES ('f4945155-6bfd-41ae-b078-766bc1ea4b16', 'SMK-ADM-001', 'System Administrator', 'प्रणाली प्रशासक', '6000000001', 'ADMIN', NULL, NULL, NULL, NULL, '10:00', '18:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.464', '2026-11-08 09:46:38.464');
INSERT INTO public.staff VALUES ('d0cb4bdf-a6d4-4889-a1b8-303337c65890', 'SMK-OF-001', 'Office Clerk 1', NULL, '6000000002', 'OFFICE_STAFF', NULL, '14a7dee6-96a3-4252-91e8-74ccf49c0094', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 'Establishment', '10:00', '18:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.488', '2026-11-08 09:46:38.488');
INSERT INTO public.staff VALUES ('c71d3794-3b95-49f3-a2e4-cf030e602af4', 'SMK-OF-002', 'Office Clerk 2', NULL, '6000000003', 'OFFICE_STAFF', NULL, '14a7dee6-96a3-4252-91e8-74ccf49c0094', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 'Establishment', '10:00', '18:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.493', '2026-11-08 09:46:38.493');
INSERT INTO public.staff VALUES ('b25ed7c9-e93d-475c-98dd-5f657a218b0e', 'SMK-WI-01', 'Ward Inspector 01', NULL, '6000000004', 'WARD_INSPECTOR', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.506', '2026-11-08 09:46:38.506');
INSERT INTO public.staff VALUES ('1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', 'SMK-IN-011', 'Inspector 01-1', NULL, '6000000005', 'INSPECTOR', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.509', '2026-11-08 09:46:38.509');
INSERT INTO public.staff VALUES ('4ce4c489-37f4-4c87-8fd8-3d8ddad38e14', 'SMK-WK-0111', 'Worker 01-1-1', NULL, '6000000006', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.513', '2026-11-08 09:46:38.513');
INSERT INTO public.staff VALUES ('57174472-8908-47b8-9418-b0f67fcb9be8', 'SMK-WK-0112', 'Worker 01-1-2', NULL, '6000000007', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.685', '2026-11-08 09:46:38.685');
INSERT INTO public.staff VALUES ('6f6a0390-9ccf-41e6-acc2-202d09fe20cd', 'SMK-WK-0113', 'Worker 01-1-3', NULL, '6000000008', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.696', '2026-11-08 09:46:38.696');
INSERT INTO public.staff VALUES ('8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'SMK-IN-012', 'Inspector 01-2', NULL, '6000000009', 'INSPECTOR', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.705', '2026-11-08 09:46:38.705');
INSERT INTO public.staff VALUES ('26b7cec8-d5a1-4b7b-b023-3fd5d17028ee', 'SMK-WK-0121', 'Worker 01-2-1', NULL, '6000000010', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.709', '2026-11-08 09:46:38.709');
INSERT INTO public.staff VALUES ('7ad6073a-f0d8-4e82-8183-3e7ecc24b98e', 'SMK-WK-0122', 'Worker 01-2-2', NULL, '6000000011', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.718', '2026-11-08 09:46:38.718');
INSERT INTO public.staff VALUES ('c114ac97-afc7-4ede-af0e-bd5039351511', 'SMK-WK-0123', 'Worker 01-2-3', NULL, '6000000012', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.727', '2026-11-08 09:46:38.727');
INSERT INTO public.staff VALUES ('e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'SMK-WI-02', 'Ward Inspector 02', NULL, '6000000013', 'WARD_INSPECTOR', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.738', '2026-11-08 09:46:38.738');
INSERT INTO public.staff VALUES ('fb4fa339-47be-4f2f-8553-9aa81a693338', 'SMK-IN-021', 'Inspector 02-1', NULL, '6000000014', 'INSPECTOR', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.742', '2026-11-08 09:46:38.742');
INSERT INTO public.staff VALUES ('52f04af5-82e0-4533-ad86-e02ea40b85e8', 'SMK-WK-0211', 'Worker 02-1-1', NULL, '6000000015', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.748', '2026-11-08 09:46:38.748');
INSERT INTO public.staff VALUES ('ed500543-383c-4527-9c46-b290de8bedc2', 'SMK-WK-0212', 'Worker 02-1-2', NULL, '6000000016', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.756', '2026-11-08 09:46:38.756');
INSERT INTO public.staff VALUES ('dc690444-aff6-4221-a727-3ea091217b18', 'SMK-WK-0213', 'Worker 02-1-3', NULL, '6000000017', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.763', '2026-11-08 09:46:38.763');
INSERT INTO public.staff VALUES ('add46000-d127-44ff-aef3-aee2a556fe75', 'SMK-IN-022', 'Inspector 02-2', NULL, '6000000018', 'INSPECTOR', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.768', '2026-11-08 09:46:38.768');
INSERT INTO public.staff VALUES ('2a7b4754-a706-4cd6-9d16-eb7c719939e2', 'SMK-WK-0221', 'Worker 02-2-1', NULL, '6000000019', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, 'add46000-d127-44ff-aef3-aee2a556fe75', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.771', '2026-11-08 09:46:38.771');
INSERT INTO public.staff VALUES ('685049ed-3775-4ee5-92d4-f5ef2a1a7509', 'SMK-WK-0222', 'Worker 02-2-2', NULL, '6000000020', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, 'add46000-d127-44ff-aef3-aee2a556fe75', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.785', '2026-11-08 09:46:38.785');
INSERT INTO public.staff VALUES ('90933fdc-6a92-4339-9786-ca41fb4d97a4', 'SMK-WK-0223', 'Worker 02-2-3', NULL, '6000000021', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, 'add46000-d127-44ff-aef3-aee2a556fe75', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.792', '2026-11-08 09:46:38.792');
INSERT INTO public.staff VALUES ('ee3250d9-202c-4cb6-815f-3d67d999f660', 'SMK-WI-03', 'Ward Inspector 03', NULL, '6000000022', 'WARD_INSPECTOR', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.799', '2026-11-08 09:46:38.799');
INSERT INTO public.staff VALUES ('3c2bad96-7ab6-4c0a-b283-20a8f99226e7', 'SMK-IN-031', 'Inspector 03-1', NULL, '6000000023', 'INSPECTOR', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, 'ee3250d9-202c-4cb6-815f-3d67d999f660', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.803', '2026-11-08 09:46:38.803');
INSERT INTO public.staff VALUES ('3e24938a-ecd0-4321-b3fe-b94400da23e2', 'SMK-WK-0311', 'Worker 03-1-1', NULL, '6000000024', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.806', '2026-11-08 09:46:38.806');
INSERT INTO public.staff VALUES ('7cd0bed1-bc5f-4540-a2db-735e0f4451a0', 'SMK-WK-0312', 'Worker 03-1-2', NULL, '6000000025', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.811', '2026-11-08 09:46:38.811');
INSERT INTO public.staff VALUES ('6fa74fd9-f342-434b-a0a8-284eece16ecf', 'SMK-WK-0313', 'Worker 03-1-3', NULL, '6000000026', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.817', '2026-11-08 09:46:38.817');
INSERT INTO public.staff VALUES ('384c7960-c0c1-4c52-9999-4d5a0d754061', 'SMK-IN-032', 'Inspector 03-2', NULL, '6000000027', 'INSPECTOR', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, 'ee3250d9-202c-4cb6-815f-3d67d999f660', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.821', '2026-11-08 09:46:38.821');
INSERT INTO public.staff VALUES ('707426c4-978d-4854-be0c-bf0c820e9ef7', 'SMK-WK-0321', 'Worker 03-2-1', NULL, '6000000028', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, '384c7960-c0c1-4c52-9999-4d5a0d754061', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.823', '2026-11-08 09:46:38.823');
INSERT INTO public.staff VALUES ('3006567d-4045-4ae2-9987-5b93c590f300', 'SMK-WK-0322', 'Worker 03-2-2', NULL, '6000000029', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, '384c7960-c0c1-4c52-9999-4d5a0d754061', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.829', '2026-11-08 09:46:38.829');
INSERT INTO public.staff VALUES ('c758685d-416d-4d14-9857-cf0c5c8fa90b', 'SMK-WK-0323', 'Worker 03-2-3', NULL, '6000000030', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, '384c7960-c0c1-4c52-9999-4d5a0d754061', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.834', '2026-11-08 09:46:38.834');
INSERT INTO public.staff VALUES ('4984fabe-025b-495f-812d-fb86b02ca78f', 'SMK-WI-04', 'Ward Inspector 04', NULL, '6000000031', 'WARD_INSPECTOR', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.841', '2026-11-08 09:46:38.841');
INSERT INTO public.staff VALUES ('361e9572-8258-4e32-9a10-8850dcd9b9b6', 'SMK-IN-041', 'Inspector 04-1', NULL, '6000000032', 'INSPECTOR', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, '4984fabe-025b-495f-812d-fb86b02ca78f', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.843', '2026-11-08 09:46:38.843');
INSERT INTO public.staff VALUES ('7375f2c0-6abd-4822-9c5c-69c5447bbc71', 'SMK-WK-0411', 'Worker 04-1-1', NULL, '6000000033', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, '361e9572-8258-4e32-9a10-8850dcd9b9b6', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.845', '2026-11-08 09:46:38.845');
INSERT INTO public.staff VALUES ('80dd0a0f-d774-4726-ba50-1367cf963902', 'SMK-WK-0412', 'Worker 04-1-2', NULL, '6000000034', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, '361e9572-8258-4e32-9a10-8850dcd9b9b6', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.85', '2026-11-08 09:46:38.85');
INSERT INTO public.staff VALUES ('a56d540a-f9ee-4cbc-b0dd-bfb83dc2fcf0', 'SMK-WK-0413', 'Worker 04-1-3', NULL, '6000000035', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, '361e9572-8258-4e32-9a10-8850dcd9b9b6', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.855', '2026-11-08 09:46:38.855');
INSERT INTO public.staff VALUES ('6bade25b-f379-4cea-84d7-5bb641434ee2', 'SMK-WK-0422', 'Worker 04-2-2', NULL, '6000000038', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, 'a53c69d0-2a64-405c-ac99-b4a321c839b4', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.875', '2026-11-08 09:46:38.875');
INSERT INTO public.staff VALUES ('a53c69d0-2a64-405c-ac99-b4a321c839b4', 'SMK-IN-042', 'Inspector 04-2', NULL, '6000000036', 'INSPECTOR', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, '4984fabe-025b-495f-812d-fb86b02ca78f', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.86', '2026-11-08 09:46:38.86');
INSERT INTO public.staff VALUES ('f867428a-6edb-4827-b20d-1e9497c75495', 'SMK-WK-0421', 'Worker 04-2-1', NULL, '6000000037', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, 'a53c69d0-2a64-405c-ac99-b4a321c839b4', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.869', '2026-11-08 09:46:38.869');
INSERT INTO public.staff VALUES ('9b2ab153-d7bb-49a7-8a63-18ef0366e03a', 'SMK-WK-0423', 'Worker 04-2-3', NULL, '6000000039', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, 'a53c69d0-2a64-405c-ac99-b4a321c839b4', 'Sanitation', '06:00', '14:00', NULL, 1, NULL, 1, '2026-11-08 09:46:38.884', '2026-11-08 09:46:38.884');


--
-- Data for Name: alerts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: daily_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.daily_assignments VALUES ('103cd087-cdcb-4013-a193-545202b0522a', NULL, '2026-11-08', '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', 'INSPECTOR', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('8f196f61-73ba-451d-886a-99382d5127d9', NULL, '2026-11-08', '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'INSPECTOR', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('b7802059-8c82-4076-84ab-d6184b28120f', NULL, '2026-11-08', 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'INSPECTOR', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('00d310f2-7f2b-42df-9c56-26dd6ae5aa68', NULL, '2026-11-08', 'add46000-d127-44ff-aef3-aee2a556fe75', 'INSPECTOR', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'add46000-d127-44ff-aef3-aee2a556fe75', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('847e3f46-cd36-4851-b684-7a3e51aafdba', NULL, '2026-11-08', '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', 'INSPECTOR', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('3baaf68b-3f6f-4fa4-b4f4-afd63e7bca51', NULL, '2026-11-08', '384c7960-c0c1-4c52-9999-4d5a0d754061', 'INSPECTOR', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '384c7960-c0c1-4c52-9999-4d5a0d754061', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('1b4d3c23-7acf-4f6b-84f4-855cd3ad85a1', NULL, '2026-11-08', '361e9572-8258-4e32-9a10-8850dcd9b9b6', 'INSPECTOR', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', '361e9572-8258-4e32-9a10-8850dcd9b9b6', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('38308b5b-3114-4224-a6a5-370b3f53e955', NULL, '2026-11-08', 'a53c69d0-2a64-405c-ac99-b4a321c839b4', 'INSPECTOR', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', 'a53c69d0-2a64-405c-ac99-b4a321c839b4', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('4783b96a-ca4c-47cc-bf8c-f01294df6647', NULL, '2026-11-08', '4ce4c489-37f4-4c87-8fd8-3d8ddad38e14', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('5f5f5c1c-8119-4700-9c4a-bcc333ad5936', NULL, '2026-11-08', '57174472-8908-47b8-9418-b0f67fcb9be8', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('950f46e3-e9c2-417a-b677-bfea660b7cc3', NULL, '2026-11-08', '6f6a0390-9ccf-41e6-acc2-202d09fe20cd', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('705c75a5-7c0c-4a0f-b786-e196e9a0082b', NULL, '2026-11-08', '26b7cec8-d5a1-4b7b-b023-3fd5d17028ee', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('004424c4-e8b9-4a47-b989-cc33f51709f9', NULL, '2026-11-08', '7ad6073a-f0d8-4e82-8183-3e7ecc24b98e', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('7287fe44-5de4-460d-b425-2fe92c8f0ca0', NULL, '2026-11-08', 'c114ac97-afc7-4ede-af0e-bd5039351511', 'WORKER', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('f68a2138-a100-4a88-9c40-f22d6a0b9885', NULL, '2026-11-08', '52f04af5-82e0-4533-ad86-e02ea40b85e8', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('f265f2e5-e211-49d3-879d-8909849a9728', NULL, '2026-11-08', 'ed500543-383c-4527-9c46-b290de8bedc2', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('168f0495-9277-439f-9a72-cf6bfef29d7d', NULL, '2026-11-08', 'dc690444-aff6-4221-a727-3ea091217b18', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('a38e31ae-4e78-4429-9c2c-aeaa4e496fc9', NULL, '2026-11-08', '2a7b4754-a706-4cd6-9d16-eb7c719939e2', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'add46000-d127-44ff-aef3-aee2a556fe75', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('cccdaf15-fd32-4578-9c7e-95ffad768f3e', NULL, '2026-11-08', '685049ed-3775-4ee5-92d4-f5ef2a1a7509', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'add46000-d127-44ff-aef3-aee2a556fe75', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('b7a6a3f0-b657-4f16-966f-a2d5575e05fb', NULL, '2026-11-08', '90933fdc-6a92-4339-9786-ca41fb4d97a4', 'WORKER', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'add46000-d127-44ff-aef3-aee2a556fe75', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('4c7274e5-7652-43c6-a3bc-6d0ecff77d48', NULL, '2026-11-08', '3e24938a-ecd0-4321-b3fe-b94400da23e2', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('735a8041-ac05-4c61-9c03-98f60e71048a', NULL, '2026-11-08', '7cd0bed1-bc5f-4540-a2db-735e0f4451a0', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('2b400eff-0253-4c92-b457-1e7fbc8158ad', NULL, '2026-11-08', '6fa74fd9-f342-434b-a0a8-284eece16ecf', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('07757dd1-b3cb-471e-87fb-e8069d8ee1aa', NULL, '2026-11-08', '707426c4-978d-4854-be0c-bf0c820e9ef7', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '384c7960-c0c1-4c52-9999-4d5a0d754061', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('c88b534b-90ad-4bcf-ada4-540b213d0886', NULL, '2026-11-08', '3006567d-4045-4ae2-9987-5b93c590f300', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '384c7960-c0c1-4c52-9999-4d5a0d754061', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('835ab698-c225-4275-89ab-57a6be6f49f6', NULL, '2026-11-08', 'c758685d-416d-4d14-9857-cf0c5c8fa90b', 'WORKER', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '384c7960-c0c1-4c52-9999-4d5a0d754061', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('9672cdcb-21d5-4621-8dad-e65334bb87a5', NULL, '2026-11-08', '7375f2c0-6abd-4822-9c5c-69c5447bbc71', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', '361e9572-8258-4e32-9a10-8850dcd9b9b6', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('a1b83892-8749-4530-8500-753a58828f26', NULL, '2026-11-08', '80dd0a0f-d774-4726-ba50-1367cf963902', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', '361e9572-8258-4e32-9a10-8850dcd9b9b6', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('63f40f12-a727-4783-94a1-83d4b87cce42', NULL, '2026-11-08', 'a56d540a-f9ee-4cbc-b0dd-bfb83dc2fcf0', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', '361e9572-8258-4e32-9a10-8850dcd9b9b6', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('ce672446-53cf-43cc-8059-2cbde32e6240', NULL, '2026-11-08', 'f867428a-6edb-4827-b20d-1e9497c75495', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', 'a53c69d0-2a64-405c-ac99-b4a321c839b4', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('83f40f25-5fcc-49d0-a7a6-2a5a3eed529f', NULL, '2026-11-08', '6bade25b-f379-4cea-84d7-5bb641434ee2', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', 'a53c69d0-2a64-405c-ac99-b4a321c839b4', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');
INSERT INTO public.daily_assignments VALUES ('832fecc1-25ff-4212-8779-996e2fe7ac7c', NULL, '2026-11-08', '9b2ab153-d7bb-49a7-8a63-18ef0366e03a', 'WORKER', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', 'a53c69d0-2a64-405c-ac99-b4a321c839b4', 'STANDING_ROSTER', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', '2026-11-08 09:46:38.897', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.897', '2026-11-08 09:46:38.897');


--
-- Data for Name: attendance_logs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: audit_log; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.audit_log VALUES ('73776746-a739-49d1-95f1-d12368b0296e', '2026-11-08 09:46:38.469', NULL, NULL, 'STAFF_CREATED', 'staff', 'f4945155-6bfd-41ae-b078-766bc1ea4b16', NULL, NULL, '{"employeeCode":"SMK-ADM-001","role":"ADMIN","homeWardId":null,"officeId":null}');
INSERT INTO public.audit_log VALUES ('6f790417-05a4-4e6b-87aa-a6e6bf5cc0b4', '2026-11-08 09:46:38.483', NULL, NULL, 'OFFICE_CREATED', 'office', '14a7dee6-96a3-4252-91e8-74ccf49c0094', NULL, NULL, '{"code":"HQ"}');
INSERT INTO public.audit_log VALUES ('d8f7eb94-5bc7-4d91-84a0-99ccef8e63bd', '2026-11-08 09:46:38.489', NULL, NULL, 'STAFF_CREATED', 'staff', 'd0cb4bdf-a6d4-4889-a1b8-303337c65890', NULL, NULL, '{"employeeCode":"SMK-OF-001","role":"OFFICE_STAFF","homeWardId":null,"officeId":"14a7dee6-96a3-4252-91e8-74ccf49c0094"}');
INSERT INTO public.audit_log VALUES ('ad9cd3fe-28e5-493a-9ff1-28342366d331', '2026-11-08 09:46:38.494', NULL, NULL, 'STAFF_CREATED', 'staff', 'c71d3794-3b95-49f3-a2e4-cf030e602af4', NULL, NULL, '{"employeeCode":"SMK-OF-002","role":"OFFICE_STAFF","homeWardId":null,"officeId":"14a7dee6-96a3-4252-91e8-74ccf49c0094"}');
INSERT INTO public.audit_log VALUES ('df21c2fc-ca62-4113-aee8-91d7a408cd38', '2026-11-08 09:46:38.502', NULL, NULL, 'WARD_CREATED', 'ward', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', NULL, NULL, '{"code":"W01"}');
INSERT INTO public.audit_log VALUES ('bca2f8bf-34a5-49e9-b8a0-7287adb810ce', '2026-11-08 09:46:38.507', NULL, NULL, 'STAFF_CREATED', 'staff', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', NULL, NULL, '{"employeeCode":"SMK-WI-01","role":"WARD_INSPECTOR","homeWardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","officeId":null}');
INSERT INTO public.audit_log VALUES ('7685499f-afce-4efa-9516-cffa16d329f1', '2026-11-08 09:46:38.51', NULL, NULL, 'STAFF_CREATED', 'staff', '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', NULL, NULL, '{"employeeCode":"SMK-IN-011","role":"INSPECTOR","homeWardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","officeId":null}');
INSERT INTO public.audit_log VALUES ('d6c79b2a-74d9-4193-9b35-b023753004c1', '2026-11-08 09:46:38.514', NULL, NULL, 'STAFF_CREATED', 'staff', '4ce4c489-37f4-4c87-8fd8-3d8ddad38e14', NULL, NULL, '{"employeeCode":"SMK-WK-0111","role":"WORKER","homeWardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","officeId":null}');
INSERT INTO public.audit_log VALUES ('efee32a4-7b8f-4282-8a66-c39fe91205ec', '2026-11-08 09:46:38.68', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'ab33b9c9-677b-4966-801b-34b146d0cbf2', NULL, NULL, '{"wardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","inspectorId":"1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8","workerId":"4ce4c489-37f4-4c87-8fd8-3d8ddad38e14"}');
INSERT INTO public.audit_log VALUES ('e0a325f0-6309-411d-8809-e05d7e8f9f53', '2026-11-08 09:46:38.686', NULL, NULL, 'STAFF_CREATED', 'staff', '57174472-8908-47b8-9418-b0f67fcb9be8', NULL, NULL, '{"employeeCode":"SMK-WK-0112","role":"WORKER","homeWardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","officeId":null}');
INSERT INTO public.audit_log VALUES ('0df441ae-34d7-4ecc-85f4-72f53a776f75', '2026-11-08 09:46:38.692', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '2b02dce6-60be-498e-97b4-f40e80e0575a', NULL, NULL, '{"wardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","inspectorId":"1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8","workerId":"57174472-8908-47b8-9418-b0f67fcb9be8"}');
INSERT INTO public.audit_log VALUES ('5a0c329b-4abc-4c5d-b860-b6ea0b638234', '2026-11-08 09:46:38.697', NULL, NULL, 'STAFF_CREATED', 'staff', '6f6a0390-9ccf-41e6-acc2-202d09fe20cd', NULL, NULL, '{"employeeCode":"SMK-WK-0113","role":"WORKER","homeWardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","officeId":null}');
INSERT INTO public.audit_log VALUES ('19fcd25f-65bc-4cf0-bc54-cfd0d4ab2cf7', '2026-11-08 09:46:38.702', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '6cdbe2c4-7a12-419f-ab79-14a7d60ac0b0', NULL, NULL, '{"wardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","inspectorId":"1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8","workerId":"6f6a0390-9ccf-41e6-acc2-202d09fe20cd"}');
INSERT INTO public.audit_log VALUES ('f91577f9-40a9-49bf-8af2-1e7c61bc6deb', '2026-11-08 09:46:38.706', NULL, NULL, 'STAFF_CREATED', 'staff', '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', NULL, NULL, '{"employeeCode":"SMK-IN-012","role":"INSPECTOR","homeWardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","officeId":null}');
INSERT INTO public.audit_log VALUES ('4d075a96-1782-4a2e-915c-a9964e9e34fe', '2026-11-08 09:46:38.71', NULL, NULL, 'STAFF_CREATED', 'staff', '26b7cec8-d5a1-4b7b-b023-3fd5d17028ee', NULL, NULL, '{"employeeCode":"SMK-WK-0121","role":"WORKER","homeWardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","officeId":null}');
INSERT INTO public.audit_log VALUES ('0927ef53-f8b3-4a80-a7be-67afaf95c9db', '2026-11-08 09:46:38.714', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'd7abcd7e-cabe-44aa-af6d-f4d6f4b292a9', NULL, NULL, '{"wardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","inspectorId":"8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2","workerId":"26b7cec8-d5a1-4b7b-b023-3fd5d17028ee"}');
INSERT INTO public.audit_log VALUES ('8fa0d6d7-0fec-4bb0-bb36-e2d580737589', '2026-11-08 09:46:38.719', NULL, NULL, 'STAFF_CREATED', 'staff', '7ad6073a-f0d8-4e82-8183-3e7ecc24b98e', NULL, NULL, '{"employeeCode":"SMK-WK-0122","role":"WORKER","homeWardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","officeId":null}');
INSERT INTO public.audit_log VALUES ('619f4fee-0fd8-4a59-943c-5cdc8810d7cd', '2026-11-08 09:46:38.723', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '995e02c0-ad2b-482f-a58a-b47897895bec', NULL, NULL, '{"wardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","inspectorId":"8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2","workerId":"7ad6073a-f0d8-4e82-8183-3e7ecc24b98e"}');
INSERT INTO public.audit_log VALUES ('1fc48505-d0f7-4439-b5d5-21c8dfa9b975', '2026-11-08 09:46:38.728', NULL, NULL, 'STAFF_CREATED', 'staff', 'c114ac97-afc7-4ede-af0e-bd5039351511', NULL, NULL, '{"employeeCode":"SMK-WK-0123","role":"WORKER","homeWardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","officeId":null}');
INSERT INTO public.audit_log VALUES ('15e836e4-d599-4dd6-bac6-ed5fb9c76a52', '2026-11-08 09:46:38.733', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '3cbe018b-c3f1-4513-840d-18ea19fc3120', NULL, NULL, '{"wardId":"ced16d59-8a22-4f8e-a38c-3dd1d6e133b9","inspectorId":"8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2","workerId":"c114ac97-afc7-4ede-af0e-bd5039351511"}');
INSERT INTO public.audit_log VALUES ('a4ec613e-78b0-4093-8412-d4fa3e28edfb', '2026-11-08 09:46:38.735', NULL, NULL, 'WARD_CREATED', 'ward', '9e133849-01f5-441f-929e-ad21a145ef72', NULL, NULL, '{"code":"W02"}');
INSERT INTO public.audit_log VALUES ('99961b7a-abc3-4d5b-9637-b7fde212e1d5', '2026-11-08 09:46:38.739', NULL, NULL, 'STAFF_CREATED', 'staff', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', NULL, NULL, '{"employeeCode":"SMK-WI-02","role":"WARD_INSPECTOR","homeWardId":"9e133849-01f5-441f-929e-ad21a145ef72","officeId":null}');
INSERT INTO public.audit_log VALUES ('e15109fb-5e1e-48f0-9e60-bcea59a914bc', '2026-11-08 09:46:38.743', NULL, NULL, 'STAFF_CREATED', 'staff', 'fb4fa339-47be-4f2f-8553-9aa81a693338', NULL, NULL, '{"employeeCode":"SMK-IN-021","role":"INSPECTOR","homeWardId":"9e133849-01f5-441f-929e-ad21a145ef72","officeId":null}');
INSERT INTO public.audit_log VALUES ('61ecbd94-dd07-46fd-9e9e-1eed2dd90212', '2026-11-08 09:46:38.748', NULL, NULL, 'STAFF_CREATED', 'staff', '52f04af5-82e0-4533-ad86-e02ea40b85e8', NULL, NULL, '{"employeeCode":"SMK-WK-0211","role":"WORKER","homeWardId":"9e133849-01f5-441f-929e-ad21a145ef72","officeId":null}');
INSERT INTO public.audit_log VALUES ('7dc4541c-0086-43a5-b36a-d3cc589303db', '2026-11-08 09:46:38.753', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '79f954da-4969-4d2d-a960-fceddb50bfd4', NULL, NULL, '{"wardId":"9e133849-01f5-441f-929e-ad21a145ef72","inspectorId":"fb4fa339-47be-4f2f-8553-9aa81a693338","workerId":"52f04af5-82e0-4533-ad86-e02ea40b85e8"}');
INSERT INTO public.audit_log VALUES ('56722451-e6e0-49f0-b267-959ad46635cb', '2026-11-08 09:46:38.757', NULL, NULL, 'STAFF_CREATED', 'staff', 'ed500543-383c-4527-9c46-b290de8bedc2', NULL, NULL, '{"employeeCode":"SMK-WK-0212","role":"WORKER","homeWardId":"9e133849-01f5-441f-929e-ad21a145ef72","officeId":null}');
INSERT INTO public.audit_log VALUES ('dc94bb07-7f65-419c-895e-e225af9a1923', '2026-11-08 09:46:38.76', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'b7199d96-6826-44fa-885d-04dd208f079d', NULL, NULL, '{"wardId":"9e133849-01f5-441f-929e-ad21a145ef72","inspectorId":"fb4fa339-47be-4f2f-8553-9aa81a693338","workerId":"ed500543-383c-4527-9c46-b290de8bedc2"}');
INSERT INTO public.audit_log VALUES ('99ac2bc7-e3fe-46e9-b6ac-d6034062f804', '2026-11-08 09:46:38.763', NULL, NULL, 'STAFF_CREATED', 'staff', 'dc690444-aff6-4221-a727-3ea091217b18', NULL, NULL, '{"employeeCode":"SMK-WK-0213","role":"WORKER","homeWardId":"9e133849-01f5-441f-929e-ad21a145ef72","officeId":null}');
INSERT INTO public.audit_log VALUES ('eae88114-4e30-414f-a722-a068b1832452', '2026-11-08 09:46:38.766', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '30f9f13c-d291-4620-8d55-f029047a1881', NULL, NULL, '{"wardId":"9e133849-01f5-441f-929e-ad21a145ef72","inspectorId":"fb4fa339-47be-4f2f-8553-9aa81a693338","workerId":"dc690444-aff6-4221-a727-3ea091217b18"}');
INSERT INTO public.audit_log VALUES ('b03eb112-bac3-4374-a18d-93d0d0a9fbfe', '2026-11-08 09:46:38.769', NULL, NULL, 'STAFF_CREATED', 'staff', 'add46000-d127-44ff-aef3-aee2a556fe75', NULL, NULL, '{"employeeCode":"SMK-IN-022","role":"INSPECTOR","homeWardId":"9e133849-01f5-441f-929e-ad21a145ef72","officeId":null}');
INSERT INTO public.audit_log VALUES ('5193539e-422b-4f5a-9655-fdea5d90e828', '2026-11-08 09:46:38.772', NULL, NULL, 'STAFF_CREATED', 'staff', '2a7b4754-a706-4cd6-9d16-eb7c719939e2', NULL, NULL, '{"employeeCode":"SMK-WK-0221","role":"WORKER","homeWardId":"9e133849-01f5-441f-929e-ad21a145ef72","officeId":null}');
INSERT INTO public.audit_log VALUES ('98db4d89-57c4-4be9-923a-46a34cb8faa2', '2026-11-08 09:46:38.79', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'b316fabd-8176-4a6e-bdd1-c889a133205f', NULL, NULL, '{"wardId":"9e133849-01f5-441f-929e-ad21a145ef72","inspectorId":"add46000-d127-44ff-aef3-aee2a556fe75","workerId":"685049ed-3775-4ee5-92d4-f5ef2a1a7509"}');
INSERT INTO public.audit_log VALUES ('7f767856-cce7-4d2e-ad5e-cf79a74f6a7a', '2026-11-08 09:46:38.793', NULL, NULL, 'STAFF_CREATED', 'staff', '90933fdc-6a92-4339-9786-ca41fb4d97a4', NULL, NULL, '{"employeeCode":"SMK-WK-0223","role":"WORKER","homeWardId":"9e133849-01f5-441f-929e-ad21a145ef72","officeId":null}');
INSERT INTO public.audit_log VALUES ('61c38d8f-bd51-49d6-a130-fb5b818a92b0', '2026-11-08 09:46:38.809', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '1ebdd443-633d-4f96-ac0e-9fe201d71c06', NULL, NULL, '{"wardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","inspectorId":"3c2bad96-7ab6-4c0a-b283-20a8f99226e7","workerId":"3e24938a-ecd0-4321-b3fe-b94400da23e2"}');
INSERT INTO public.audit_log VALUES ('59a0caf3-52b3-42e4-901c-052cc4277807', '2026-11-08 09:46:38.812', NULL, NULL, 'STAFF_CREATED', 'staff', '7cd0bed1-bc5f-4540-a2db-735e0f4451a0', NULL, NULL, '{"employeeCode":"SMK-WK-0312","role":"WORKER","homeWardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","officeId":null}');
INSERT INTO public.audit_log VALUES ('2c3d534c-3ce2-4608-9618-dd50b423f787', '2026-11-08 09:46:38.819', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '6827d1ca-efbc-4146-babd-92db3e96db6c', NULL, NULL, '{"wardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","inspectorId":"3c2bad96-7ab6-4c0a-b283-20a8f99226e7","workerId":"6fa74fd9-f342-434b-a0a8-284eece16ecf"}');
INSERT INTO public.audit_log VALUES ('f104a2fb-aed7-4cff-949a-56c3549f6ed5', '2026-11-08 09:46:38.821', NULL, NULL, 'STAFF_CREATED', 'staff', '384c7960-c0c1-4c52-9999-4d5a0d754061', NULL, NULL, '{"employeeCode":"SMK-IN-032","role":"INSPECTOR","homeWardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","officeId":null}');
INSERT INTO public.audit_log VALUES ('a51d67f6-8456-490d-9334-cc2d4c9173e2', '2026-11-08 09:46:38.824', NULL, NULL, 'STAFF_CREATED', 'staff', '707426c4-978d-4854-be0c-bf0c820e9ef7', NULL, NULL, '{"employeeCode":"SMK-WK-0321","role":"WORKER","homeWardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","officeId":null}');
INSERT INTO public.audit_log VALUES ('ea6dc6b9-d6e8-4b69-a7b8-5a98e2efa44d', '2026-11-08 09:46:38.832', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '3fc8e8db-40a2-42b2-9ba8-22b27d244b75', NULL, NULL, '{"wardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","inspectorId":"384c7960-c0c1-4c52-9999-4d5a0d754061","workerId":"3006567d-4045-4ae2-9987-5b93c590f300"}');
INSERT INTO public.audit_log VALUES ('89334ef5-5863-4566-815b-81f1664a8b8f', '2026-11-08 09:46:38.835', NULL, NULL, 'STAFF_CREATED', 'staff', 'c758685d-416d-4d14-9857-cf0c5c8fa90b', NULL, NULL, '{"employeeCode":"SMK-WK-0323","role":"WORKER","homeWardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","officeId":null}');
INSERT INTO public.audit_log VALUES ('7208868b-81ce-4ee7-8a17-41b7d5dc3bee', '2026-11-08 09:46:38.848', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'bfa195ba-f99e-4d51-825b-afad1d198c74', NULL, NULL, '{"wardId":"3d905e55-6ab0-455b-8596-80642db2d862","inspectorId":"361e9572-8258-4e32-9a10-8850dcd9b9b6","workerId":"7375f2c0-6abd-4822-9c5c-69c5447bbc71"}');
INSERT INTO public.audit_log VALUES ('930560f2-bc31-445f-864b-cbf1b8f4c453', '2026-11-08 09:46:38.851', NULL, NULL, 'STAFF_CREATED', 'staff', '80dd0a0f-d774-4726-ba50-1367cf963902', NULL, NULL, '{"employeeCode":"SMK-WK-0412","role":"WORKER","homeWardId":"3d905e55-6ab0-455b-8596-80642db2d862","officeId":null}');
INSERT INTO public.audit_log VALUES ('f3ddac92-bbaf-4d06-b140-4ee14169023e', '2026-11-08 09:46:38.859', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '3f52300f-59cb-4df6-b1db-577e5d045709', NULL, NULL, '{"wardId":"3d905e55-6ab0-455b-8596-80642db2d862","inspectorId":"361e9572-8258-4e32-9a10-8850dcd9b9b6","workerId":"a56d540a-f9ee-4cbc-b0dd-bfb83dc2fcf0"}');
INSERT INTO public.audit_log VALUES ('69ff6b08-b73f-41c4-94e7-218ee50e592e', '2026-11-08 09:46:38.866', NULL, NULL, 'STAFF_CREATED', 'staff', 'a53c69d0-2a64-405c-ac99-b4a321c839b4', NULL, NULL, '{"employeeCode":"SMK-IN-042","role":"INSPECTOR","homeWardId":"3d905e55-6ab0-455b-8596-80642db2d862","officeId":null}');
INSERT INTO public.audit_log VALUES ('f3752441-4b57-4b03-a491-685b9131d02f', '2026-11-08 09:46:38.87', NULL, NULL, 'STAFF_CREATED', 'staff', 'f867428a-6edb-4827-b20d-1e9497c75495', NULL, NULL, '{"employeeCode":"SMK-WK-0421","role":"WORKER","homeWardId":"3d905e55-6ab0-455b-8596-80642db2d862","officeId":null}');
INSERT INTO public.audit_log VALUES ('8a668e00-4e7c-4eca-b2cf-db0f5acc44f9', '2026-11-08 09:46:38.88', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'eec063eb-60f7-43ef-bdb9-b84902151ed7', NULL, NULL, '{"wardId":"3d905e55-6ab0-455b-8596-80642db2d862","inspectorId":"a53c69d0-2a64-405c-ac99-b4a321c839b4","workerId":"6bade25b-f379-4cea-84d7-5bb641434ee2"}');
INSERT INTO public.audit_log VALUES ('301f74b4-e869-4dc2-a66f-2ff9846e057e', '2026-11-08 09:46:38.885', NULL, NULL, 'STAFF_CREATED', 'staff', '9b2ab153-d7bb-49a7-8a63-18ef0366e03a', NULL, NULL, '{"employeeCode":"SMK-WK-0423","role":"WORKER","homeWardId":"3d905e55-6ab0-455b-8596-80642db2d862","officeId":null}');
INSERT INTO public.audit_log VALUES ('8673c260-136d-481e-9ba6-82a3797eacc9', '2026-11-08 09:46:38.775', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '12dc8266-0dc6-4c3b-b24b-3bd70f6f282b', NULL, NULL, '{"wardId":"9e133849-01f5-441f-929e-ad21a145ef72","inspectorId":"add46000-d127-44ff-aef3-aee2a556fe75","workerId":"2a7b4754-a706-4cd6-9d16-eb7c719939e2"}');
INSERT INTO public.audit_log VALUES ('17b2f961-7825-4254-a405-056489a2739e', '2026-11-08 09:46:38.787', NULL, NULL, 'STAFF_CREATED', 'staff', '685049ed-3775-4ee5-92d4-f5ef2a1a7509', NULL, NULL, '{"employeeCode":"SMK-WK-0222","role":"WORKER","homeWardId":"9e133849-01f5-441f-929e-ad21a145ef72","officeId":null}');
INSERT INTO public.audit_log VALUES ('fe669e9a-0df7-4f74-ade2-e582a6fac96f', '2026-11-08 09:46:38.795', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'd3d5bba8-73d6-4cb3-9732-e4cd386f7189', NULL, NULL, '{"wardId":"9e133849-01f5-441f-929e-ad21a145ef72","inspectorId":"add46000-d127-44ff-aef3-aee2a556fe75","workerId":"90933fdc-6a92-4339-9786-ca41fb4d97a4"}');
INSERT INTO public.audit_log VALUES ('c6bcd34a-0e7a-43ff-b38d-63c2d9b77e61', '2026-11-08 09:46:38.797', NULL, NULL, 'WARD_CREATED', 'ward', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', NULL, NULL, '{"code":"W03"}');
INSERT INTO public.audit_log VALUES ('543b0db6-ab60-4e52-8ddc-253c65c7f11c', '2026-11-08 09:46:38.8', NULL, NULL, 'STAFF_CREATED', 'staff', 'ee3250d9-202c-4cb6-815f-3d67d999f660', NULL, NULL, '{"employeeCode":"SMK-WI-03","role":"WARD_INSPECTOR","homeWardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","officeId":null}');
INSERT INTO public.audit_log VALUES ('de6d7a49-a77c-4e39-84f5-9e32d63606b5', '2026-11-08 09:46:38.803', NULL, NULL, 'STAFF_CREATED', 'staff', '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', NULL, NULL, '{"employeeCode":"SMK-IN-031","role":"INSPECTOR","homeWardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","officeId":null}');
INSERT INTO public.audit_log VALUES ('86e21b1b-867b-4aa7-8305-b4313607a377', '2026-11-08 09:46:38.806', NULL, NULL, 'STAFF_CREATED', 'staff', '3e24938a-ecd0-4321-b3fe-b94400da23e2', NULL, NULL, '{"employeeCode":"SMK-WK-0311","role":"WORKER","homeWardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","officeId":null}');
INSERT INTO public.audit_log VALUES ('f4d1a33d-4f79-4f09-a0bb-316ccd89ecd3', '2026-11-08 09:46:38.815', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'ac1feb6d-7be8-49fe-b544-a0b0fd6cbfa0', NULL, NULL, '{"wardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","inspectorId":"3c2bad96-7ab6-4c0a-b283-20a8f99226e7","workerId":"7cd0bed1-bc5f-4540-a2db-735e0f4451a0"}');
INSERT INTO public.audit_log VALUES ('2bff9da6-cd9e-4314-85ab-73c606e737fd', '2026-11-08 09:46:38.817', NULL, NULL, 'STAFF_CREATED', 'staff', '6fa74fd9-f342-434b-a0a8-284eece16ecf', NULL, NULL, '{"employeeCode":"SMK-WK-0313","role":"WORKER","homeWardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","officeId":null}');
INSERT INTO public.audit_log VALUES ('080a43e2-3bfb-4db1-9a17-a5b8d6222803', '2026-11-08 09:46:38.826', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'd130bc22-4c4d-4b1f-ac81-cbb99f030e6f', NULL, NULL, '{"wardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","inspectorId":"384c7960-c0c1-4c52-9999-4d5a0d754061","workerId":"707426c4-978d-4854-be0c-bf0c820e9ef7"}');
INSERT INTO public.audit_log VALUES ('404e1a7d-ba2f-42d7-b6d5-df07dda09506', '2026-11-08 09:46:38.83', NULL, NULL, 'STAFF_CREATED', 'staff', '3006567d-4045-4ae2-9987-5b93c590f300', NULL, NULL, '{"employeeCode":"SMK-WK-0322","role":"WORKER","homeWardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","officeId":null}');
INSERT INTO public.audit_log VALUES ('f7c70662-7f78-4080-9786-0cde92e51a23', '2026-11-08 09:46:38.837', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '53b82b64-811a-40ae-b4d7-cd234fd4d581', NULL, NULL, '{"wardId":"af0e65d2-3617-4c56-bf5d-869e74f6ca4a","inspectorId":"384c7960-c0c1-4c52-9999-4d5a0d754061","workerId":"c758685d-416d-4d14-9857-cf0c5c8fa90b"}');
INSERT INTO public.audit_log VALUES ('5f9be084-9279-4dbb-81ec-d3e5f3ac99da', '2026-11-08 09:46:38.838', NULL, NULL, 'WARD_CREATED', 'ward', '3d905e55-6ab0-455b-8596-80642db2d862', NULL, NULL, '{"code":"W04"}');
INSERT INTO public.audit_log VALUES ('8709f22d-0f0e-4dd6-9e46-b17eb4409e24', '2026-11-08 09:46:38.841', NULL, NULL, 'STAFF_CREATED', 'staff', '4984fabe-025b-495f-812d-fb86b02ca78f', NULL, NULL, '{"employeeCode":"SMK-WI-04","role":"WARD_INSPECTOR","homeWardId":"3d905e55-6ab0-455b-8596-80642db2d862","officeId":null}');
INSERT INTO public.audit_log VALUES ('97d16892-bafc-452f-bf41-73084fc88e1f', '2026-11-08 09:46:38.843', NULL, NULL, 'STAFF_CREATED', 'staff', '361e9572-8258-4e32-9a10-8850dcd9b9b6', NULL, NULL, '{"employeeCode":"SMK-IN-041","role":"INSPECTOR","homeWardId":"3d905e55-6ab0-455b-8596-80642db2d862","officeId":null}');
INSERT INTO public.audit_log VALUES ('32234ec7-8438-45c3-a805-cbdd093a1be4', '2026-11-08 09:46:38.846', NULL, NULL, 'STAFF_CREATED', 'staff', '7375f2c0-6abd-4822-9c5c-69c5447bbc71', NULL, NULL, '{"employeeCode":"SMK-WK-0411","role":"WORKER","homeWardId":"3d905e55-6ab0-455b-8596-80642db2d862","officeId":null}');
INSERT INTO public.audit_log VALUES ('96800929-eb0f-4e51-a9c0-bd4026078f6c', '2026-11-08 09:46:38.853', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'fd30f2d9-7761-4b00-8b77-14b9fb2e82ec', NULL, NULL, '{"wardId":"3d905e55-6ab0-455b-8596-80642db2d862","inspectorId":"361e9572-8258-4e32-9a10-8850dcd9b9b6","workerId":"80dd0a0f-d774-4726-ba50-1367cf963902"}');
INSERT INTO public.audit_log VALUES ('2853b6c9-741d-493e-804f-1789b6cc79b8', '2026-11-08 09:46:38.856', NULL, NULL, 'STAFF_CREATED', 'staff', 'a56d540a-f9ee-4cbc-b0dd-bfb83dc2fcf0', NULL, NULL, '{"employeeCode":"SMK-WK-0413","role":"WORKER","homeWardId":"3d905e55-6ab0-455b-8596-80642db2d862","officeId":null}');
INSERT INTO public.audit_log VALUES ('7004e168-18a2-40bf-b53d-57c3672c7489', '2026-11-08 09:46:38.873', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', '2b7d764f-c21b-4408-a385-e7735a08d45b', NULL, NULL, '{"wardId":"3d905e55-6ab0-455b-8596-80642db2d862","inspectorId":"a53c69d0-2a64-405c-ac99-b4a321c839b4","workerId":"f867428a-6edb-4827-b20d-1e9497c75495"}');
INSERT INTO public.audit_log VALUES ('09764d9e-1679-4dc8-9c19-275e13be7453', '2026-11-08 09:46:38.876', NULL, NULL, 'STAFF_CREATED', 'staff', '6bade25b-f379-4cea-84d7-5bb641434ee2', NULL, NULL, '{"employeeCode":"SMK-WK-0422","role":"WORKER","homeWardId":"3d905e55-6ab0-455b-8596-80642db2d862","officeId":null}');
INSERT INTO public.audit_log VALUES ('bbd3a499-fdd9-46c3-9f18-198c8973a19f', '2026-11-08 09:46:38.887', NULL, NULL, 'ROSTER_CREATED', 'standing_roster', 'd49cb6bd-bbe5-40dc-8ac1-f21a1e8ee1d7', NULL, NULL, '{"wardId":"3d905e55-6ab0-455b-8596-80642db2d862","inspectorId":"a53c69d0-2a64-405c-ac99-b4a321c839b4","workerId":"9b2ab153-d7bb-49a7-8a63-18ef0366e03a"}');
INSERT INTO public.audit_log VALUES ('a747522d-6113-45a4-99ad-0af2fb45fd55', '2026-11-08 09:46:38.902', NULL, NULL, 'ASSIGNMENTS_GENERATED', 'daily_assignment', NULL, NULL, NULL, '{"date":"2026-11-08","created":32,"wardId":null}');


--
-- Data for Name: auth_otps; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: auth_sessions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: citizen_complaints; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: conversations; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: conversation_participants; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: face_templates; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: holidays; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: job_locks; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: leave_requests; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: liveness_challenges; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: location_pings; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: messages; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: push_tokens; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: regularization_requests; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: route_summaries; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: shifts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: spot_checks; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: standing_rosters; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.standing_rosters VALUES ('ab33b9c9-677b-4966-801b-34b146d0cbf2', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', '4ce4c489-37f4-4c87-8fd8-3d8ddad38e14', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.668', '2026-11-08 09:46:38.668');
INSERT INTO public.standing_rosters VALUES ('2b02dce6-60be-498e-97b4-f40e80e0575a', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', '57174472-8908-47b8-9418-b0f67fcb9be8', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.69', '2026-11-08 09:46:38.69');
INSERT INTO public.standing_rosters VALUES ('6cdbe2c4-7a12-419f-ab79-14a7d60ac0b0', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '1a9654ca-3582-43fa-b2e2-18dfc6d7ecf8', '6f6a0390-9ccf-41e6-acc2-202d09fe20cd', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.701', '2026-11-08 09:46:38.701');
INSERT INTO public.standing_rosters VALUES ('d7abcd7e-cabe-44aa-af6d-f4d6f4b292a9', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', '26b7cec8-d5a1-4b7b-b023-3fd5d17028ee', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.713', '2026-11-08 09:46:38.713');
INSERT INTO public.standing_rosters VALUES ('995e02c0-ad2b-482f-a58a-b47897895bec', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', '7ad6073a-f0d8-4e82-8183-3e7ecc24b98e', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.722', '2026-11-08 09:46:38.722');
INSERT INTO public.standing_rosters VALUES ('3cbe018b-c3f1-4513-840d-18ea19fc3120', 'ced16d59-8a22-4f8e-a38c-3dd1d6e133b9', 'b25ed7c9-e93d-475c-98dd-5f657a218b0e', '8fb43ea5-9c2f-48eb-ab0f-9f9ad563f8b2', 'c114ac97-afc7-4ede-af0e-bd5039351511', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.732', '2026-11-08 09:46:38.732');
INSERT INTO public.standing_rosters VALUES ('79f954da-4969-4d2d-a960-fceddb50bfd4', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'fb4fa339-47be-4f2f-8553-9aa81a693338', '52f04af5-82e0-4533-ad86-e02ea40b85e8', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.752', '2026-11-08 09:46:38.752');
INSERT INTO public.standing_rosters VALUES ('b7199d96-6826-44fa-885d-04dd208f079d', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'ed500543-383c-4527-9c46-b290de8bedc2', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.759', '2026-11-08 09:46:38.759');
INSERT INTO public.standing_rosters VALUES ('30f9f13c-d291-4620-8d55-f029047a1881', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'fb4fa339-47be-4f2f-8553-9aa81a693338', 'dc690444-aff6-4221-a727-3ea091217b18', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.766', '2026-11-08 09:46:38.766');
INSERT INTO public.standing_rosters VALUES ('12dc8266-0dc6-4c3b-b24b-3bd70f6f282b', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'add46000-d127-44ff-aef3-aee2a556fe75', '2a7b4754-a706-4cd6-9d16-eb7c719939e2', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.774', '2026-11-08 09:46:38.774');
INSERT INTO public.standing_rosters VALUES ('b316fabd-8176-4a6e-bdd1-c889a133205f', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'add46000-d127-44ff-aef3-aee2a556fe75', '685049ed-3775-4ee5-92d4-f5ef2a1a7509', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.789', '2026-11-08 09:46:38.789');
INSERT INTO public.standing_rosters VALUES ('d3d5bba8-73d6-4cb3-9732-e4cd386f7189', '9e133849-01f5-441f-929e-ad21a145ef72', 'e09e9e2b-8e76-4081-837e-6e08d28ca7ca', 'add46000-d127-44ff-aef3-aee2a556fe75', '90933fdc-6a92-4339-9786-ca41fb4d97a4', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.795', '2026-11-08 09:46:38.795');
INSERT INTO public.standing_rosters VALUES ('1ebdd443-633d-4f96-ac0e-9fe201d71c06', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', '3e24938a-ecd0-4321-b3fe-b94400da23e2', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.808', '2026-11-08 09:46:38.808');
INSERT INTO public.standing_rosters VALUES ('ac1feb6d-7be8-49fe-b544-a0b0fd6cbfa0', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', '7cd0bed1-bc5f-4540-a2db-735e0f4451a0', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.814', '2026-11-08 09:46:38.814');
INSERT INTO public.standing_rosters VALUES ('6827d1ca-efbc-4146-babd-92db3e96db6c', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '3c2bad96-7ab6-4c0a-b283-20a8f99226e7', '6fa74fd9-f342-434b-a0a8-284eece16ecf', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.819', '2026-11-08 09:46:38.819');
INSERT INTO public.standing_rosters VALUES ('d130bc22-4c4d-4b1f-ac81-cbb99f030e6f', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '384c7960-c0c1-4c52-9999-4d5a0d754061', '707426c4-978d-4854-be0c-bf0c820e9ef7', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.826', '2026-11-08 09:46:38.826');
INSERT INTO public.standing_rosters VALUES ('3fc8e8db-40a2-42b2-9ba8-22b27d244b75', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '384c7960-c0c1-4c52-9999-4d5a0d754061', '3006567d-4045-4ae2-9987-5b93c590f300', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.832', '2026-11-08 09:46:38.832');
INSERT INTO public.standing_rosters VALUES ('53b82b64-811a-40ae-b4d7-cd234fd4d581', 'af0e65d2-3617-4c56-bf5d-869e74f6ca4a', 'ee3250d9-202c-4cb6-815f-3d67d999f660', '384c7960-c0c1-4c52-9999-4d5a0d754061', 'c758685d-416d-4d14-9857-cf0c5c8fa90b', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.837', '2026-11-08 09:46:38.837');
INSERT INTO public.standing_rosters VALUES ('bfa195ba-f99e-4d51-825b-afad1d198c74', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', '361e9572-8258-4e32-9a10-8850dcd9b9b6', '7375f2c0-6abd-4822-9c5c-69c5447bbc71', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.848', '2026-11-08 09:46:38.848');
INSERT INTO public.standing_rosters VALUES ('fd30f2d9-7761-4b00-8b77-14b9fb2e82ec', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', '361e9572-8258-4e32-9a10-8850dcd9b9b6', '80dd0a0f-d774-4726-ba50-1367cf963902', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.852', '2026-11-08 09:46:38.852');
INSERT INTO public.standing_rosters VALUES ('3f52300f-59cb-4df6-b1db-577e5d045709', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', '361e9572-8258-4e32-9a10-8850dcd9b9b6', 'a56d540a-f9ee-4cbc-b0dd-bfb83dc2fcf0', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.858', '2026-11-08 09:46:38.858');
INSERT INTO public.standing_rosters VALUES ('2b7d764f-c21b-4408-a385-e7735a08d45b', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', 'a53c69d0-2a64-405c-ac99-b4a321c839b4', 'f867428a-6edb-4827-b20d-1e9497c75495', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.872', '2026-11-08 09:46:38.872');
INSERT INTO public.standing_rosters VALUES ('eec063eb-60f7-43ef-bdb9-b84902151ed7', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', 'a53c69d0-2a64-405c-ac99-b4a321c839b4', '6bade25b-f379-4cea-84d7-5bb641434ee2', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.879', '2026-11-08 09:46:38.879');
INSERT INTO public.standing_rosters VALUES ('d49cb6bd-bbe5-40dc-8ac1-f21a1e8ee1d7', '3d905e55-6ab0-455b-8596-80642db2d862', '4984fabe-025b-495f-812d-fb86b02ca78f', 'a53c69d0-2a64-405c-ac99-b4a321c839b4', '9b2ab153-d7bb-49a7-8a63-18ef0366e03a', 1, 'f4945155-6bfd-41ae-b078-766bc1ea4b16', 1, '2026-11-08 09:46:38.887', '2026-11-08 09:46:38.887');


--
-- Data for Name: tamper_events; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: tasks; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: task_updates; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: uploads; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: ward_daily_summaries; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.migrations_id_seq', 18, true);


--
-- PostgreSQL database dump complete
--

\unrestrict CIge2F5RnOI2qhylkZB8Y80IeF3S8Nh9vzQdNlFr0tCrp4BpdTsklRupPqSOJSZ


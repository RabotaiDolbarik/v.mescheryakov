--
-- PostgreSQL database dump
--

\restrict 1cxlglZU2515I5obEAFIaGKoxnO7atRPpAHGSGwYhFvBkz8ugYOi5FH6ifF6jMM

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-07 15:53:57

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

DROP DATABASE IF EXISTS "v.mescheryakov";
--
-- TOC entry 5276 (class 1262 OID 16619)
-- Name: v.mescheryakov; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "v.mescheryakov" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'Russian_Russia.1251';


\unrestrict 1cxlglZU2515I5obEAFIaGKoxnO7atRPpAHGSGwYhFvBkz8ugYOi5FH6ifF6jMM
\connect "v.mescheryakov"
\restrict 1cxlglZU2515I5obEAFIaGKoxnO7atRPpAHGSGwYhFvBkz8ugYOi5FH6ifF6jMM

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
-- TOC entry 2 (class 3079 OID 16620)
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- TOC entry 5277 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 225 (class 1259 OID 17389)
-- Name: client; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.client (
    client_id bigint NOT NULL,
    full_name text NOT NULL,
    email text NOT NULL,
    phone text NOT NULL,
    birth_date date NOT NULL,
    membership_tier text NOT NULL,
    joined_at date DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT ck_client_birth CHECK (((birth_date >= '1930-01-01'::date) AND (birth_date <= (CURRENT_DATE - '14 years'::interval)))),
    CONSTRAINT ck_client_email CHECK ((email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'::text)),
    CONSTRAINT ck_client_phone CHECK ((phone ~ '^\+?[0-9]{10,15}$'::text)),
    CONSTRAINT ck_client_tier CHECK ((membership_tier = ANY (ARRAY['basic'::text, 'standard'::text, 'vip'::text])))
);


--
-- TOC entry 224 (class 1259 OID 17388)
-- Name: client_client_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.client ALTER COLUMN client_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.client_client_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 228 (class 1259 OID 17446)
-- Name: enrollment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.enrollment (
    class_id bigint NOT NULL,
    client_id bigint NOT NULL,
    enrolled_at timestamp with time zone DEFAULT now() NOT NULL,
    attendance_status text DEFAULT 'registered'::text NOT NULL,
    rating smallint,
    CONSTRAINT ck_enrollment_attendance CHECK ((attendance_status = ANY (ARRAY['registered'::text, 'attended'::text, 'no_show'::text, 'cancelled'::text]))),
    CONSTRAINT ck_enrollment_rating CHECK (((rating IS NULL) OR ((rating >= 1) AND (rating <= 5))))
);


--
-- TOC entry 221 (class 1259 OID 17347)
-- Name: hall; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hall (
    hall_id bigint NOT NULL,
    code text NOT NULL,
    title text NOT NULL,
    floor smallint NOT NULL,
    area_sqm numeric(6,2) NOT NULL,
    max_capacity smallint NOT NULL,
    CONSTRAINT ck_hall_area CHECK (((area_sqm > (10)::numeric) AND (area_sqm <= (2000)::numeric))),
    CONSTRAINT ck_hall_capacity CHECK (((max_capacity >= 1) AND (max_capacity <= 200))),
    CONSTRAINT ck_hall_code_len CHECK (((char_length(code) >= 2) AND (char_length(code) <= 16))),
    CONSTRAINT ck_hall_floor CHECK (((floor >= '-1'::integer) AND (floor <= 10)))
);


--
-- TOC entry 220 (class 1259 OID 17346)
-- Name: hall_hall_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.hall ALTER COLUMN hall_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hall_hall_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 223 (class 1259 OID 17367)
-- Name: trainer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trainer (
    trainer_id bigint NOT NULL,
    full_name text NOT NULL,
    email text NOT NULL,
    specialization text NOT NULL,
    hourly_rate numeric(10,2) NOT NULL,
    hired_at date DEFAULT CURRENT_DATE NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_trainer_email CHECK ((email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'::text)),
    CONSTRAINT ck_trainer_hired CHECK ((hired_at >= '2010-01-01'::date)),
    CONSTRAINT ck_trainer_rate CHECK (((hourly_rate >= (500)::numeric) AND (hourly_rate <= (50000)::numeric)))
);


--
-- TOC entry 222 (class 1259 OID 17366)
-- Name: trainer_trainer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.trainer ALTER COLUMN trainer_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.trainer_trainer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 227 (class 1259 OID 17413)
-- Name: workout_class; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.workout_class (
    class_id bigint NOT NULL,
    hall_id bigint NOT NULL,
    trainer_id bigint NOT NULL,
    title text NOT NULL,
    discipline text NOT NULL,
    difficulty text NOT NULL,
    period tstzrange NOT NULL,
    capacity_limit smallint NOT NULL,
    status text DEFAULT 'scheduled'::text NOT NULL,
    CONSTRAINT ck_workout_class_capacity CHECK (((capacity_limit >= 1) AND (capacity_limit <= 200))),
    CONSTRAINT ck_workout_class_difficulty CHECK ((difficulty = ANY (ARRAY['beginner'::text, 'intermediate'::text, 'advanced'::text]))),
    CONSTRAINT ck_workout_class_period CHECK (((NOT isempty(period)) AND lower_inc(period) AND (NOT upper_inc(period)))),
    CONSTRAINT ck_workout_class_status CHECK ((status = ANY (ARRAY['scheduled'::text, 'completed'::text, 'cancelled'::text])))
);


--
-- TOC entry 226 (class 1259 OID 17412)
-- Name: workout_class_class_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.workout_class ALTER COLUMN class_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.workout_class_class_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 5267 (class 0 OID 17389)
-- Dependencies: 225
-- Data for Name: client; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.client (client_id, full_name, email, phone, birth_date, membership_tier, joined_at) FROM stdin;
1	Ivan Petrov	ivan.petrov@mail.local	+79001112201	1995-04-12	vip	2023-01-15
2	Maria Smirnova	maria.smirnova@mail.local	+79001112202	1998-08-23	standard	2023-03-10
3	Artem Kuznetsov	artem.kuznetsov@mail.local	+79001112203	1991-12-05	vip	2022-11-01
4	Daria Popova	daria.popova@mail.local	+79001112204	2000-02-19	basic	2024-02-14
5	Nikita Vasiliev	nikita.vasiliev@mail.local	+79001112205	1993-07-30	standard	2023-06-20
6	Ekaterina Petrova	ekaterina.p@mail.local	+79001112206	1997-11-11	vip	2022-09-05
7	Andrey Sokolov	andrey.sokolov@mail.local	+79001112207	1988-03-25	standard	2023-08-18
8	Alina Mikhailova	alina.m@mail.local	+79001112208	2001-06-14	basic	2024-05-01
9	Denis Fedorov	denis.fedorov@mail.local	+79001112209	1994-09-09	standard	2023-10-12
10	Svetlana Morozova	svetlana.m@mail.local	+79001112210	1990-01-28	vip	2022-05-19
11	Egor Volkov	egor.volkov@mail.local	+79001112211	1999-05-03	basic	2024-07-22
12	Polina Alexeeva	polina.a@mail.local	+79001112212	1996-10-17	standard	2023-12-01
13	Mikhail Lebedev	mikhail.l@mail.local	+79001112213	1985-12-30	vip	2021-08-14
14	Ksenia Semenova	ksenia.s@mail.local	+79001112214	2002-04-08	basic	2024-09-10
15	Vladimir Egorov	vladimir.e@mail.local	+79001112215	1992-08-19	standard	2023-04-27
16	Yulia Nikolaeva	yulia.n@mail.local	+79001112216	1997-03-02	basic	2024-11-03
\.


--
-- TOC entry 5270 (class 0 OID 17446)
-- Dependencies: 228
-- Data for Name: enrollment; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.enrollment (class_id, client_id, enrolled_at, attendance_status, rating) FROM stdin;
1	1	2026-11-08 14:00:00+03	attended	5
1	3	2026-11-08 15:20:00+03	attended	5
1	5	2026-11-09 09:10:00+03	no_show	\N
1	7	2026-11-09 11:45:00+03	attended	4
2	1	2026-11-08 14:05:00+03	attended	4
2	2	2026-11-09 12:00:00+03	attended	5
2	6	2026-11-09 16:30:00+03	attended	\N
2	9	2026-11-10 08:00:00+03	no_show	\N
3	2	2026-11-08 18:10:00+03	attended	5
3	4	2026-11-09 10:15:00+03	attended	5
3	8	2026-11-09 19:00:00+03	attended	4
3	10	2026-11-10 09:30:00+03	attended	5
4	4	2026-11-10 11:00:00+03	attended	4
4	12	2026-11-10 14:20:00+03	attended	5
4	14	2026-11-11 08:15:00+03	no_show	\N
5	3	2026-11-10 13:00:00+03	attended	5
5	7	2026-11-10 17:40:00+03	attended	5
5	13	2026-11-11 12:10:00+03	attended	4
6	6	2026-11-11 10:00:00+03	attended	5
6	8	2026-11-11 15:50:00+03	attended	5
6	11	2026-11-12 11:30:00+03	no_show	\N
7	1	2026-11-12 09:00:00+03	attended	5
7	5	2026-11-12 14:15:00+03	attended	3
8	10	2026-11-13 16:00:00+03	attended	5
9	2	2026-11-14 12:30:00+03	attended	5
11	1	2026-12-05 10:00:00+03	registered	\N
11	3	2026-12-05 11:20:00+03	registered	\N
12	10	2026-12-06 09:45:00+03	registered	\N
\.


--
-- TOC entry 5263 (class 0 OID 17347)
-- Dependencies: 221
-- Data for Name: hall; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.hall (hall_id, code, title, floor, area_sqm, max_capacity) FROM stdin;
1	H-101	Main Cardio Arena	1	240.00	35
2	H-102	Cycling Studio	1	110.50	22
3	H-103	Functional Cross Zone	1	185.00	25
4	H-201	Zen Yoga Loft	2	130.00	20
5	H-202	Pilates & Stretch Room	2	95.00	16
6	H-203	Dance & Rhythm Hall	2	160.00	30
7	H-301	Martial Arts Dojo	3	175.50	24
8	H-302	Core & Balance Studio	3	80.00	14
9	H-303	VIP Small Group Suite	3	65.00	8
\.


--
-- TOC entry 5265 (class 0 OID 17367)
-- Dependencies: 223
-- Data for Name: trainer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.trainer (trainer_id, full_name, email, specialization, hourly_rate, hired_at, is_active) FROM stdin;
1	Alexey Gromov	a.gromov@fitclub.local	CrossFit	2800.00	2021-03-15	t
2	Elena Sokolova	e.sokolova@fitclub.local	Yoga	2400.00	2020-09-01	t
3	Dmitry Volkov	d.volkov@fitclub.local	Cycling	2500.00	2022-01-10	t
4	Marina Morozova	m.morozova@fitclub.local	Pilates	2300.00	2021-11-20	t
5	Sergey Lebedev	s.lebedev@fitclub.local	Boxing	3000.00	2019-05-14	t
6	Anna Kozlova	a.kozlova@fitclub.local	Dance	2200.00	2023-02-01	t
7	Maxim Novikov	m.novikov@fitclub.local	Functional	2600.00	2022-06-18	t
8	Olga Pavlova	o.pavlova@fitclub.local	Stretching	2100.00	2023-08-12	t
9	Igor Stepanov	i.stepanov@fitclub.local	Martial Arts	3200.00	2018-10-05	t
10	Natalia Orlova	n.orlova@fitclub.local	Yoga	2450.00	2022-04-22	t
11	Pavel Andreev	p.andreev@fitclub.local	Cycling	2350.00	2024-01-15	t
12	Victoria Zaitseva	v.zaitseva@fitclub.local	Pilates	2250.00	2023-05-30	t
13	Roman Belyaev	r.belyaev@fitclub.local	CrossFit	2750.00	2021-07-19	f
14	Tatiana Kiseleva	t.kiseleva@fitclub.local	Dance	2150.00	2020-12-03	f
15	Kirill Makarov	k.makarov@fitclub.local	Core	2000.00	2024-09-01	t
\.


--
-- TOC entry 5269 (class 0 OID 17413)
-- Dependencies: 227
-- Data for Name: workout_class; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.workout_class (class_id, hall_id, trainer_id, title, discipline, difficulty, period, capacity_limit, status) FROM stdin;
1	1	1	Morning CrossFit WOD	CrossFit	advanced	["2026-11-10 09:00:00+03","2026-11-10 10:00:00+03")	20	completed
2	2	3	Power Spin Sprint	Cycling	intermediate	["2026-11-10 10:30:00+03","2026-11-10 11:30:00+03")	18	completed
3	4	2	Hatha Yoga Flow	Yoga	beginner	["2026-11-10 12:00:00+03","2026-11-10 13:15:00+03")	16	completed
4	5	4	Classical Mat Pilates	Pilates	beginner	["2026-11-11 10:00:00+03","2026-11-11 11:00:00+03")	14	completed
5	7	5	Heavy Bag Boxing	Boxing	intermediate	["2026-11-11 18:00:00+03","2026-11-11 19:30:00+03")	16	completed
6	6	6	Latina Cardio Dance	Dance	beginner	["2026-11-12 19:00:00+03","2026-11-12 20:00:00+03")	25	completed
7	3	7	Full Body Functional	Functional	intermediate	["2026-11-13 18:30:00+03","2026-11-13 19:30:00+03")	20	completed
8	5	8	Evening Deep Stretch	Stretching	beginner	["2026-11-14 20:00:00+03","2026-11-14 21:00:00+03")	15	completed
9	4	10	Vinyasa Balance	Yoga	intermediate	["2026-11-15 11:00:00+03","2026-11-15 12:15:00+03")	16	completed
10	1	1	Extreme Metcon	CrossFit	advanced	["2026-11-16 10:00:00+03","2026-11-16 11:00:00+03")	18	cancelled
11	2	11	Endurance Ride 60	Cycling	advanced	["2026-12-10 18:00:00+03","2026-12-10 19:00:00+03")	20	scheduled
12	4	2	Sunrise Yoga	Yoga	beginner	["2026-12-11 08:30:00+03","2026-12-11 09:30:00+03")	16	scheduled
13	7	9	Kickboxing Fundamentals	Martial Arts	beginner	["2026-12-11 19:00:00+03","2026-12-11 20:30:00+03")	18	scheduled
14	8	15	Core & Posture Lab	Core	beginner	["2026-12-12 12:00:00+03","2026-12-12 13:00:00+03")	12	scheduled
\.


--
-- TOC entry 5278 (class 0 OID 0)
-- Dependencies: 224
-- Name: client_client_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.client_client_id_seq', 16, true);


--
-- TOC entry 5279 (class 0 OID 0)
-- Dependencies: 220
-- Name: hall_hall_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.hall_hall_id_seq', 9, true);


--
-- TOC entry 5280 (class 0 OID 0)
-- Dependencies: 222
-- Name: trainer_trainer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.trainer_trainer_id_seq', 15, true);


--
-- TOC entry 5281 (class 0 OID 0)
-- Dependencies: 226
-- Name: workout_class_class_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.workout_class_class_id_seq', 14, true);


--
-- TOC entry 5095 (class 2606 OID 17407)
-- Name: client client_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT client_pkey PRIMARY KEY (client_id);


--
-- TOC entry 5101 (class 2606 OID 17435)
-- Name: workout_class ex_workout_class_hall_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_class
    ADD CONSTRAINT ex_workout_class_hall_overlap EXCLUDE USING gist (hall_id WITH =, period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- TOC entry 5087 (class 2606 OID 17363)
-- Name: hall hall_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hall
    ADD CONSTRAINT hall_pkey PRIMARY KEY (hall_id);


--
-- TOC entry 5110 (class 2606 OID 17460)
-- Name: enrollment pk_enrollment; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enrollment
    ADD CONSTRAINT pk_enrollment PRIMARY KEY (class_id, client_id);


--
-- TOC entry 5091 (class 2606 OID 17385)
-- Name: trainer trainer_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trainer
    ADD CONSTRAINT trainer_pkey PRIMARY KEY (trainer_id);


--
-- TOC entry 5097 (class 2606 OID 17409)
-- Name: client uq_client_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT uq_client_email UNIQUE (email);


--
-- TOC entry 5099 (class 2606 OID 17411)
-- Name: client uq_client_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT uq_client_phone UNIQUE (phone);


--
-- TOC entry 5089 (class 2606 OID 17365)
-- Name: hall uq_hall_code; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hall
    ADD CONSTRAINT uq_hall_code UNIQUE (code);


--
-- TOC entry 5093 (class 2606 OID 17387)
-- Name: trainer uq_trainer_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trainer
    ADD CONSTRAINT uq_trainer_email UNIQUE (email);


--
-- TOC entry 5106 (class 2606 OID 17433)
-- Name: workout_class workout_class_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_class
    ADD CONSTRAINT workout_class_pkey PRIMARY KEY (class_id);


--
-- TOC entry 5107 (class 1259 OID 17475)
-- Name: ix_enrollment_attendance_rating; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_enrollment_attendance_rating ON public.enrollment USING btree (attendance_status, rating) WHERE (attendance_status = 'attended'::text);


--
-- TOC entry 5108 (class 1259 OID 17473)
-- Name: ix_enrollment_client_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_enrollment_client_id ON public.enrollment USING btree (client_id);


--
-- TOC entry 5102 (class 1259 OID 17471)
-- Name: ix_workout_class_hall_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_workout_class_hall_id ON public.workout_class USING btree (hall_id);


--
-- TOC entry 5103 (class 1259 OID 17474)
-- Name: ix_workout_class_scheduled_period; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_workout_class_scheduled_period ON public.workout_class USING gist (period) WHERE (status = 'scheduled'::text);


--
-- TOC entry 5104 (class 1259 OID 17472)
-- Name: ix_workout_class_trainer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_workout_class_trainer_id ON public.workout_class USING btree (trainer_id);


--
-- TOC entry 5113 (class 2606 OID 17461)
-- Name: enrollment fk_enrollment_class; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enrollment
    ADD CONSTRAINT fk_enrollment_class FOREIGN KEY (class_id) REFERENCES public.workout_class(class_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5114 (class 2606 OID 17466)
-- Name: enrollment fk_enrollment_client; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enrollment
    ADD CONSTRAINT fk_enrollment_client FOREIGN KEY (client_id) REFERENCES public.client(client_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5111 (class 2606 OID 17436)
-- Name: workout_class fk_workout_class_hall; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_class
    ADD CONSTRAINT fk_workout_class_hall FOREIGN KEY (hall_id) REFERENCES public.hall(hall_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5112 (class 2606 OID 17441)
-- Name: workout_class fk_workout_class_trainer; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workout_class
    ADD CONSTRAINT fk_workout_class_trainer FOREIGN KEY (trainer_id) REFERENCES public.trainer(trainer_id) ON UPDATE CASCADE ON DELETE RESTRICT;


-- Completed on 2026-12-07 15:53:57

--
-- PostgreSQL database dump complete
--

\unrestrict 1cxlglZU2515I5obEAFIaGKoxnO7atRPpAHGSGwYhFvBkz8ugYOi5FH6ifF6jMM


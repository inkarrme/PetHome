--
-- PostgreSQL database dump
--

-- Dumped from database version 16.4
-- Dumped by pg_dump version 16.4

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

--
-- Name: applications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.applications (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
)
PARTITION BY HASH (id);


SET default_table_access_method = heap;

--
-- Name: applications_old; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.applications_old (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: applications_p0; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.applications_p0 (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: applications_p1; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.applications_p1 (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: applications_p2; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.applications_p2 (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: applications_p3; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.applications_p3 (
    id uuid NOT NULL,
    pet_id integer NOT NULL,
    applicant_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    age integer NOT NULL,
    has_home boolean NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: applications_p0; Type: TABLE ATTACH; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications ATTACH PARTITION public.applications_p0 FOR VALUES WITH (modulus 4, remainder 0);


--
-- Name: applications_p1; Type: TABLE ATTACH; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications ATTACH PARTITION public.applications_p1 FOR VALUES WITH (modulus 4, remainder 1);


--
-- Name: applications_p2; Type: TABLE ATTACH; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications ATTACH PARTITION public.applications_p2 FOR VALUES WITH (modulus 4, remainder 2);


--
-- Name: applications_p3; Type: TABLE ATTACH; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications ATTACH PARTITION public.applications_p3 FOR VALUES WITH (modulus 4, remainder 3);


--
-- Name: applications applications_pkey1; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications
    ADD CONSTRAINT applications_pkey1 PRIMARY KEY (id);


--
-- Name: applications_p0 applications_p0_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications_p0
    ADD CONSTRAINT applications_p0_pkey PRIMARY KEY (id);


--
-- Name: applications_p1 applications_p1_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications_p1
    ADD CONSTRAINT applications_p1_pkey PRIMARY KEY (id);


--
-- Name: applications_p2 applications_p2_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications_p2
    ADD CONSTRAINT applications_p2_pkey PRIMARY KEY (id);


--
-- Name: applications_p3 applications_p3_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications_p3
    ADD CONSTRAINT applications_p3_pkey PRIMARY KEY (id);


--
-- Name: applications_old applications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications_old
    ADD CONSTRAINT applications_pkey PRIMARY KEY (id);


--
-- Name: idx_applications_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_applications_status ON ONLY public.applications USING btree (status);


--
-- Name: applications_p0_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX applications_p0_status_idx ON public.applications_p0 USING btree (status);


--
-- Name: applications_p1_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX applications_p1_status_idx ON public.applications_p1 USING btree (status);


--
-- Name: applications_p2_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX applications_p2_status_idx ON public.applications_p2 USING btree (status);


--
-- Name: applications_p3_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX applications_p3_status_idx ON public.applications_p3 USING btree (status);


--
-- Name: applications_p0_pkey; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.applications_pkey1 ATTACH PARTITION public.applications_p0_pkey;


--
-- Name: applications_p0_status_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.idx_applications_status ATTACH PARTITION public.applications_p0_status_idx;


--
-- Name: applications_p1_pkey; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.applications_pkey1 ATTACH PARTITION public.applications_p1_pkey;


--
-- Name: applications_p1_status_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.idx_applications_status ATTACH PARTITION public.applications_p1_status_idx;


--
-- Name: applications_p2_pkey; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.applications_pkey1 ATTACH PARTITION public.applications_p2_pkey;


--
-- Name: applications_p2_status_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.idx_applications_status ATTACH PARTITION public.applications_p2_status_idx;


--
-- Name: applications_p3_pkey; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.applications_pkey1 ATTACH PARTITION public.applications_p3_pkey;


--
-- Name: applications_p3_status_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.idx_applications_status ATTACH PARTITION public.applications_p3_status_idx;


--
-- PostgreSQL database dump complete
--


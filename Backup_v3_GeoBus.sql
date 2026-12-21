--
-- PostgreSQL database dump
--

\restrict exRUzPmYGKIEEavXqrfO7vZQhK98gGCmuwFHjMKMfcdCgiVd3ObBy0UOhCPMY2O

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-14 12:36:01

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
-- TOC entry 229 (class 1259 OID 16804)
-- Name: usuario_parada; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuario_parada (
    usuario_id integer NOT NULL,
    parada_id integer NOT NULL,
    favorito boolean DEFAULT true NOT NULL
);


ALTER TABLE public.usuario_parada OWNER TO postgres;

--
-- TOC entry 4978 (class 0 OID 16804)
-- Dependencies: 229
-- Data for Name: usuario_parada; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.usuario_parada (usuario_id, parada_id, favorito) VALUES (1, 1, true);
INSERT INTO public.usuario_parada (usuario_id, parada_id, favorito) VALUES (2, 7, true);


-- Completed on 2026-12-14 12:36:02

--
-- PostgreSQL database dump complete
--

\unrestrict exRUzPmYGKIEEavXqrfO7vZQhK98gGCmuwFHjMKMfcdCgiVd3ObBy0UOhCPMY2O


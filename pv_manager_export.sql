--
-- PostgreSQL database dump
--

-- Dumped from database version 17.3
-- Dumped by pg_dump version 17.3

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
-- Name: public; Type: SCHEMA; Schema: -; Owner: postgres
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO postgres;

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA public IS '';


--
-- Name: NotificationType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."NotificationType" AS ENUM (
    'ACCOUNT_CREATED',
    'ACCOUNT_APPROVED',
    'ACCOUNT_REJECTED',
    'APPROVAL_REQUESTED',
    'DOCUMENT_CREATED',
    'SYSTEM_NOTIFICATION'
);


ALTER TYPE public."NotificationType" OWNER TO postgres;

--
-- Name: Role; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."Role" AS ENUM (
    'COMPTABLE',
    'ADMIN',
    'USER'
);


ALTER TYPE public."Role" OWNER TO postgres;

--
-- Name: UserStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."UserStatus" AS ENUM (
    'PENDING_EMAIL_VERIFICATION',
    'PENDING_APPROVAL',
    'APPROVED',
    'REJECTED',
    'SUSPENDED'
);


ALTER TYPE public."UserStatus" OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: Account; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Account" (
    id text NOT NULL,
    "userId" text NOT NULL,
    type text NOT NULL,
    provider text NOT NULL,
    "providerAccountId" text NOT NULL,
    refresh_token text,
    access_token text,
    expires_at integer,
    token_type text,
    scope text,
    id_token text,
    session_state text
);


ALTER TABLE public."Account" OWNER TO postgres;

--
-- Name: ApprovalComment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."ApprovalComment" (
    id text NOT NULL,
    content text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "userId" text NOT NULL,
    "adminId" text NOT NULL,
    "isInternal" boolean DEFAULT false NOT NULL
);


ALTER TABLE public."ApprovalComment" OWNER TO postgres;

--
-- Name: Associe; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Associe" (
    id text NOT NULL,
    cin text NOT NULL,
    nom text NOT NULL,
    prenom text NOT NULL,
    adresse text NOT NULL,
    "nombreParts" integer NOT NULL,
    "pourcentageParts" double precision NOT NULL,
    "societeId" text NOT NULL
);


ALTER TABLE public."Associe" OWNER TO postgres;

--
-- Name: Document; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Document" (
    id text NOT NULL,
    nom text NOT NULL,
    "dateCreation" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    exercice text NOT NULL,
    "montantResultat" double precision NOT NULL,
    "montantDividendes" double precision,
    "estDeficitaire" boolean NOT NULL,
    "cheminDocx" text NOT NULL,
    "cheminPdf" text,
    envoye boolean DEFAULT false NOT NULL,
    "dateEnvoi" timestamp(3) without time zone,
    "presidentId" text,
    "societeId" text NOT NULL,
    "typePvId" text NOT NULL,
    "reportANouveauPrecedent" numeric(15,2),
    "reserveLegaleFacultativePrecedent" numeric(15,2),
    "montantReportANouveau" numeric(15,2),
    "montantReserveLegaleFacultative" numeric(15,2),
    "montantReserveLegale" numeric(15,2),
    "montantReserveStatutaire" numeric(15,2),
    "reserveLegalePrecedent" numeric(15,2),
    "reserveStatutairePrecedent" numeric(15,2),
    "montantAffecteReportANouveau" numeric(15,2),
    "montantAffecteReserveFacultative" numeric(15,2),
    "montantAffecteReserveStatutaire" numeric(15,2)
);


ALTER TABLE public."Document" OWNER TO postgres;

--
-- Name: Gerant; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Gerant" (
    id text NOT NULL,
    cin text NOT NULL,
    nom text NOT NULL,
    prenom text NOT NULL,
    adresse text NOT NULL,
    telephone text,
    statut text NOT NULL,
    "societeId" text NOT NULL
);


ALTER TABLE public."Gerant" OWNER TO postgres;

--
-- Name: Notification; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Notification" (
    id text NOT NULL,
    title text NOT NULL,
    message text NOT NULL,
    type public."NotificationType" NOT NULL,
    "isRead" boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "senderId" text NOT NULL,
    "recipientId" text NOT NULL,
    "relatedId" text
);


ALTER TABLE public."Notification" OWNER TO postgres;

--
-- Name: Session; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Session" (
    id text NOT NULL,
    "sessionToken" text NOT NULL,
    "userId" text NOT NULL,
    expires timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Session" OWNER TO postgres;

--
-- Name: Societe; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Societe" (
    id text NOT NULL,
    "raisonSociale" text NOT NULL,
    "formeJuridique" text NOT NULL,
    "siegeSocial" text NOT NULL,
    capital double precision NOT NULL,
    "activitePrincipale" text,
    email text NOT NULL,
    "identifiantFiscal" text,
    rc text,
    ice text,
    "taxeProfessionnelle" text,
    cnss text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Societe" OWNER TO postgres;

--
-- Name: SocieteUser; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."SocieteUser" (
    id text NOT NULL,
    "userId" text NOT NULL,
    "societeId" text NOT NULL,
    "dateAssigned" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."SocieteUser" OWNER TO postgres;

--
-- Name: TypePV; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."TypePV" (
    id text NOT NULL,
    nom text NOT NULL,
    description text,
    template text NOT NULL
);


ALTER TABLE public."TypePV" OWNER TO postgres;

--
-- Name: User; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."User" (
    id text NOT NULL,
    name text,
    email text NOT NULL,
    "emailVerified" timestamp(3) without time zone,
    password text,
    image text,
    role public."Role" DEFAULT 'COMPTABLE'::public."Role" NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    adresse text,
    "approvedAt" timestamp(3) without time zone,
    "approvedBy" text,
    "lastLoginAt" timestamp(3) without time zone,
    "lastLoginAttemptAt" timestamp(3) without time zone,
    "loginAttempts" integer DEFAULT 0 NOT NULL,
    "numeroOrdre" text,
    pays text,
    prenom text,
    "rejectedReason" text,
    "societeComptable" text,
    status public."UserStatus" DEFAULT 'PENDING_APPROVAL'::public."UserStatus" NOT NULL,
    telephone text,
    ville text
);


ALTER TABLE public."User" OWNER TO postgres;

--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


ALTER TABLE public._prisma_migrations OWNER TO postgres;

--
-- Data for Name: Account; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Account" (id, "userId", type, provider, "providerAccountId", refresh_token, access_token, expires_at, token_type, scope, id_token, session_state) FROM stdin;
\.


--
-- Data for Name: ApprovalComment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."ApprovalComment" (id, content, "createdAt", "userId", "adminId", "isInternal") FROM stdin;
\.


--
-- Data for Name: Associe; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Associe" (id, cin, nom, prenom, adresse, "nombreParts", "pourcentageParts", "societeId") FROM stdin;
cmasqyjax0004ffgsfnuymls9	AB123456	ALAMI	Mohammed	456 Rue des Roses, Casablanca	500	50	cmasqyj990000ffgs9j9vbjq7
cmasqyjbb0006ffgsllni6zya	CD789012	BENNANI	Sara	789 Boulevard Anfa, Casablanca	500	50	cmasqyj990000ffgs9j9vbjq7
cmasqyjbi0008ffgs39bsuoc7	EF456789	TAZI	Karim	12 Rue Abdelmoumen, Casablanca	700	70	cmasqyj9v0001ffgs308mj45r
cmasqyjbu000affgs8o402fqj	GH012345	LAHLOU	Fatima	56 Avenue Hassan II, Casablanca	300	30	cmasqyj9v0001ffgs308mj45r
cmasqyjc0000cffgso5047e7w	IJ345678	BENSOUDA	Ahmed	23 Rue de la Plage, Agadir	400	40	cmasqyjaj0002ffgs4cfma3wz
cmasqyjc9000effgsvbnr3dkc	KL678901	BOUALAM	Nadia	45 Boulevard Mohamed V, Agadir	400	40	cmasqyjaj0002ffgs4cfma3wz
cmasqyjcg000gffgslpexxvcw	MN234567	CHRAIBI	Youssef	78 Avenue des FAR, Agadir	200	20	cmasqyjaj0002ffgs4cfma3wz
cmatfteym0006fff05abxc2p0	S345627	Al Morabiti	Kamal Eddine	379 BD MED V APPT 1 BIS RABAT	100	1	cmatfomng0002fff0w6kjiwr4
\.


--
-- Data for Name: Document; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Document" (id, nom, "dateCreation", exercice, "montantResultat", "montantDividendes", "estDeficitaire", "cheminDocx", "cheminPdf", envoye, "dateEnvoi", "presidentId", "societeId", "typePvId", "reportANouveauPrecedent", "reserveLegaleFacultativePrecedent", "montantReportANouveau", "montantReserveLegaleFacultative", "montantReserveLegale", "montantReserveStatutaire", "reserveLegalePrecedent", "reserveStatutairePrecedent", "montantAffecteReportANouveau", "montantAffecteReserveFacultative", "montantAffecteReserveStatutaire") FROM stdin;
cmatef1j30001fff0e9yk1urv	AGADIR PECHE - PV d'affectation de résultats bénéficiaires - 2025	2025-05-18 08:32:49.017	2025	24000	0	f	C:\\Users\\lesbu\\Videos\\pv windsurf\\gestion_pv\\pv-manager\\public\\documents\\cmatef1j30001fff0e9yk1urv.docx	\N	f	\N	\N	cmasqyjaj0002ffgs4cfma3wz	cmasaa8tr0001ff1wqp0hgym2	23000.00	0.00	20000.00	1000.00	\N	3000.00	\N	12000.00	\N	\N	\N
cmatfy1k4000afff04temwqvw	YOUR CONSULTING - PV d'affectation de résultats bénéficiaires - 2025	2025-05-18 09:15:35.138	2025	60000	0	f	C:\\Users\\lesbu\\Videos\\pv windsurf\\gestion_pv\\pv-manager\\public\\documents\\cmatfy1k4000afff04temwqvw.docx	\N	f	\N	\N	cmatfomng0002fff0w6kjiwr4	cmasaa8tr0001ff1wqp0hgym2	16000.00	1000.00	18000.00	20000.00	\N	22000.00	\N	6000.00	\N	\N	\N
cmath3c6p0003ffd4gorcuarj	YOUR CONSULTING - PV d'affectation de résultats déficitaires - 2025	2025-05-18 09:47:41.807	2025	-12000	0	t	C:\\Users\\lesbu\\Videos\\pv windsurf\\gestion_pv\\pv-manager\\public\\documents\\cmath3c6p0003ffd4gorcuarj.docx	\N	f	\N	\N	cmatfomng0002fff0w6kjiwr4	cmasaa8tn0000ff1w4kz6kdcd	9000.00	0.00	-12000.00	\N	\N	\N	\N	3000.00	\N	\N	\N
cmatib49n0001fffo6aq2e1s4	YOUR CONSULTING - PV de répartition de dividendes - 2025	2025-05-18 10:21:44.407	2025	17000	16000	f	C:\\Users\\lesbu\\Videos\\pv windsurf\\gestion_pv\\pv-manager\\public\\documents\\cmatib49n0001fffo6aq2e1s4.docx	\N	f	\N	\N	cmatfomng0002fff0w6kjiwr4	cmasaa8tu0002ff1w9zefbq66	6000.00	2000.00	\N	3000.00	\N	3000.00	\N	7000.00	\N	\N	\N
cmatihtit0003fffo9wgxrz3d	YOUR CONSULTING - PV mixte (affectation de résultats déficitaires et répartition de dividendes) - 2025	2025-05-18 10:26:57.075	2025	15000	3500	f	C:\\Users\\lesbu\\Videos\\pv windsurf\\gestion_pv\\pv-manager\\public\\documents\\cmatihtit0003fffo9wgxrz3d.docx	\N	f	\N	\N	cmatfomng0002fff0w6kjiwr4	cmasaa8tx0003ff1w4zu3s71z	-7000.00	1000.00	10000.00	500.00	\N	1000.00	\N	2000.00	\N	\N	\N
\.


--
-- Data for Name: Gerant; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Gerant" (id, cin, nom, prenom, adresse, telephone, statut, "societeId") FROM stdin;
cmasqyjcs000iffgsoul64p7k	AB123456	ALAMI	Mohammed	456 Rue des Roses, Casablanca	0612345678	Président	cmasqyj990000ffgs9j9vbjq7
cmasqyjcz000kffgsdll1qoit	EF456789	TAZI	Karim	12 Rue Abdelmoumen, Casablanca	0661234567	Gérant	cmasqyj9v0001ffgs308mj45r
cmasqyjd8000mffgsrealopuo	IJ345678	BENSOUDA	Ahmed	23 Rue de la Plage, Agadir	0678901234	Directeur Général	cmasqyjaj0002ffgs4cfma3wz
cmatfuyqq0008fff0onfvc6yr	S345627	Al Morabiti	Kamal Eddine	379 BD MED V APPT 1 BIS RABAT	0661335828	GERANT	cmatfomng0002fff0w6kjiwr4
\.


--
-- Data for Name: Notification; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Notification" (id, title, message, type, "isRead", "createdAt", "senderId", "recipientId", "relatedId") FROM stdin;
cmas94a9y0004fflc20gc5xzj	Nouvelle demande d'inscription	Al Morabiti Kamal Eddine (YOUR CONSULTING) a créé un compte comptable et attend votre approbation.	APPROVAL_REQUESTED	f	2025-05-17 13:16:42.886	cmas9491z0002fflcbmrkmkms	cmas93b7w0001fflcw0cfuhq9	\N
cmas9s5310006fflcxth1tcft	Compte approuvé	Votre compte a été approuvé. Vous pouvez maintenant vous connecter.	ACCOUNT_APPROVED	f	2025-05-17 13:35:15.901	cmas93b7w0001fflcw0cfuhq9	cmas9491z0002fflcbmrkmkms	\N
cmaspwaxn0002ffno0behl2ie	Nouvelle demande d'inscription	Saoud Hatim (HATIM COMPTA) a créé un compte comptable et attend votre approbation.	APPROVAL_REQUESTED	f	2025-05-17 21:06:23.963	cmaspw9yo0000ffno4om4ch1i	cmas93b7w0001fflcw0cfuhq9	\N
cmaspzrox0004ffno0vuv0oys	Compte approuvé	Votre compte a été approuvé. Vous pouvez maintenant vous connecter.	ACCOUNT_APPROVED	f	2025-05-17 21:09:05.65	cmas93b7w0001fflcw0cfuhq9	cmaspw9yo0000ffno4om4ch1i	\N
\.


--
-- Data for Name: Session; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Session" (id, "sessionToken", "userId", expires) FROM stdin;
\.


--
-- Data for Name: Societe; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Societe" (id, "raisonSociale", "formeJuridique", "siegeSocial", capital, "activitePrincipale", email, "identifiantFiscal", rc, ice, "taxeProfessionnelle", cnss, "createdAt", "updatedAt") FROM stdin;
cmasqyj990000ffgs9j9vbjq7	SARL EXEMPLE	SARL	123 Avenue Mohammed V, Casablanca	100000	Commerce	contact@exemple.ma	IF123456	RC123456	ICE123456789	TP12345	CNSS12345	2025-05-17 21:36:07.678	2025-05-17 21:36:07.678
cmasqyj9v0001ffgs308mj45r	CASABLANCA DISTRIBUTION	SARL	45 Zone Industrielle Sidi Bernoussi, Casablanca	500000	Distribution	info@casadistribution.ma	IF654321	RC654321	ICE987654321	TP54321	CNSS54321	2025-05-17 21:36:07.699	2025-05-17 21:36:07.699
cmasqyjaj0002ffgs4cfma3wz	AGADIR PECHE	SA	12 Port d'Agadir, Agadir	1000000	Pêche	contact@agadirpeche.ma	IF789123	RC789123	ICE456123789	TP78912	CNSS78912	2025-05-17 21:36:07.723	2025-05-17 21:36:07.723
cmatfomng0002fff0w6kjiwr4	YOUR CONSULTING	SARL AU	379 Bd Mohamed V 1er Etage Appartement. 1 Bis	200000	CABINET DE CONSEIL COMPTABLE ET JURIDIQUE, SUPPORT MÉDIATIQUE	yourconsulting1@gmail.com	3382722	72681	000048267000083	3382722	CNSS78913	2025-05-18 09:08:15.916	2025-05-18 09:08:15.916
\.


--
-- Data for Name: SocieteUser; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."SocieteUser" (id, "userId", "societeId", "dateAssigned") FROM stdin;
cmasr8uvb0001ffo8g363nr6i	cmaspw9yo0000ffno4om4ch1i	cmasqyj9v0001ffgs308mj45r	2025-05-17 21:44:09.287
cmasr8uvp0003ffo8fpqzn2dl	cmaspw9yo0000ffno4om4ch1i	cmasqyj990000ffgs9j9vbjq7	2025-05-17 21:44:09.301
cmasr8uvt0005ffo8a8fl2gv6	cmaspw9yo0000ffno4om4ch1i	cmasqyjaj0002ffgs4cfma3wz	2025-05-17 21:44:09.305
cmatfomnh0004fff0rm16cyjf	cmas9491z0002fflcbmrkmkms	cmatfomng0002fff0w6kjiwr4	2025-05-18 09:08:15.916
\.


--
-- Data for Name: TypePV; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."TypePV" (id, nom, description, template) FROM stdin;
cmasaa8tn0000ff1w4kz6kdcd	PV d'affectation de résultats déficitaires	Pour les sociétés qui ont enregistré des pertes durant l'exercice	pv_deficitaire.docx
cmasaa8tr0001ff1wqp0hgym2	PV d'affectation de résultats bénéficiaires	Pour les sociétés qui ont réalisé des bénéfices et souhaitent les affecter (réserves, report à nouveau, etc.)	pv_beneficiaire.docx
cmasaa8tx0003ff1w4zu3s71z	PV mixte (affectation de résultats déficitaires et répartition de dividendes)	Combinaison d'un PV déficitaire et d'une distribution de dividendes (sur les réserves antérieures)	pv_mixte.docx
cmasaa8tu0002ff1w9zefbq66	PV de répartition de dividendes	Pour la distribution de dividendes aux actionnaires/associés	pv_dividendes.docx
\.


--
-- Data for Name: User; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."User" (id, name, email, "emailVerified", password, image, role, "createdAt", "updatedAt", adresse, "approvedAt", "approvedBy", "lastLoginAt", "lastLoginAttemptAt", "loginAttempts", "numeroOrdre", pays, prenom, "rejectedReason", "societeComptable", status, telephone, ville) FROM stdin;
cmas9491z0002fflcbmrkmkms	Al Morabiti	yourconsulting1@gmail.com	\N	$argon2id$v=19$m=65536,t=3,p=4$CexGf6RTlsBAb3F9FSyEjg$mIvCo+cmVhWgxy+KYG3E7vjWm72AL4OLLzyyUfI4TXI	\N	COMPTABLE	2025-05-17 13:16:41.304	2025-05-18 10:19:44.313	379 Bd Mohamed V 1er Etg Apprt. 1 Bis - Rabat	2025-05-17 13:35:14.954	cmas93b7w0001fflcw0cfuhq9	2025-05-18 10:19:44.311	\N	0	S368230	Maroc	Kamal Eddine	\N	YOUR CONSULTING	APPROVED	0661335828	Rabat
cmaspw9yo0000ffno4om4ch1i	Saoud	hatimhatimgh67@gmail.com	\N	$argon2id$v=19$m=65536,t=3,p=4$YlqVkb6nmT22ZediDWeh5w$G1l9vq+kP7Llb004DL6TuO2tCpxwPt1U/TQWkxTWZmQ	\N	COMPTABLE	2025-05-17 21:06:22.704	2025-05-18 10:29:45.673	rabat	2025-05-17 21:09:04.647	cmas93b7w0001fflcw0cfuhq9	2025-05-18 10:29:45.67	\N	0	S368267	Maroc	Hatim	\N	HATIM COMPTA	APPROVED	0674569834	rabat
cmas93b7w0001fflcw0cfuhq9	El yandouzi	girbest2331@gmail.com	\N	$argon2id$v=19$m=65536,t=3,p=4$1djXJEataE2d/2Eavh5xjA$qHOKKFSNoGIDxuBQ/v7iM3ztE7EJtHoE38/VYEff0q8	\N	ADMIN	2025-05-17 13:15:57.452	2025-05-20 09:37:37.555	\N	\N	\N	2025-05-20 09:37:37.543	\N	0	\N	\N	Ilyas	\N	\N	APPROVED	\N	\N
\.


--
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public._prisma_migrations (id, checksum, finished_at, migration_name, logs, rolled_back_at, started_at, applied_steps_count) FROM stdin;
e198a520-dced-4282-9458-894a60d96732	5aba60634d5cc3d8c970ebb039c004229a587f7eb60aa1c9a311ba80dc2fd1e7	2025-05-16 20:38:22.907996+01	20250424104704_init	\N	\N	2025-05-16 20:38:22.738576+01	1
0b4d52d8-2aeb-46cf-9847-0f2104469cd6	393053c848a6c68532edac6703d9432aa5df32feae5c25b45f1837e5b4421e39	2025-05-16 20:38:22.914164+01	20250426125801_split_reserves_fields	\N	\N	2025-05-16 20:38:22.909222+01	1
6cb00a2f-0d64-4c63-8fa8-8e766177cde5	4104d88bde01c25e7094024f20c7bba9f63c85cf388ff9b2f419ccc1548649b6	2025-05-16 20:38:22.919909+01	20250428095724_add_affectation_fields	\N	\N	2025-05-16 20:38:22.915493+01	1
edcf779d-06e3-404f-ad8c-f2201a4c0d41	8eb1b92714b83b31f348863fdf295f3c0dd5471e31d63f95f138f52f041b957d	2025-05-16 20:38:23.012467+01	20250516193628_add_user_roles_and_approval_system	\N	\N	2025-05-16 20:38:22.92134+01	1
\.


--
-- Name: Account Account_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Account"
    ADD CONSTRAINT "Account_pkey" PRIMARY KEY (id);


--
-- Name: ApprovalComment ApprovalComment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ApprovalComment"
    ADD CONSTRAINT "ApprovalComment_pkey" PRIMARY KEY (id);


--
-- Name: Associe Associe_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Associe"
    ADD CONSTRAINT "Associe_pkey" PRIMARY KEY (id);


--
-- Name: Document Document_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Document"
    ADD CONSTRAINT "Document_pkey" PRIMARY KEY (id);


--
-- Name: Gerant Gerant_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Gerant"
    ADD CONSTRAINT "Gerant_pkey" PRIMARY KEY (id);


--
-- Name: Notification Notification_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Notification"
    ADD CONSTRAINT "Notification_pkey" PRIMARY KEY (id);


--
-- Name: Session Session_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Session"
    ADD CONSTRAINT "Session_pkey" PRIMARY KEY (id);


--
-- Name: SocieteUser SocieteUser_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."SocieteUser"
    ADD CONSTRAINT "SocieteUser_pkey" PRIMARY KEY (id);


--
-- Name: Societe Societe_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Societe"
    ADD CONSTRAINT "Societe_pkey" PRIMARY KEY (id);


--
-- Name: TypePV TypePV_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."TypePV"
    ADD CONSTRAINT "TypePV_pkey" PRIMARY KEY (id);


--
-- Name: User User_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."User"
    ADD CONSTRAINT "User_pkey" PRIMARY KEY (id);


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: Account_provider_providerAccountId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Account_provider_providerAccountId_key" ON public."Account" USING btree (provider, "providerAccountId");


--
-- Name: Associe_cin_societeId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Associe_cin_societeId_key" ON public."Associe" USING btree (cin, "societeId");


--
-- Name: Gerant_cin_societeId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Gerant_cin_societeId_key" ON public."Gerant" USING btree (cin, "societeId");


--
-- Name: Session_sessionToken_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Session_sessionToken_key" ON public."Session" USING btree ("sessionToken");


--
-- Name: SocieteUser_userId_societeId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "SocieteUser_userId_societeId_key" ON public."SocieteUser" USING btree ("userId", "societeId");


--
-- Name: Societe_ice_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Societe_ice_key" ON public."Societe" USING btree (ice);


--
-- Name: Societe_identifiantFiscal_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Societe_identifiantFiscal_key" ON public."Societe" USING btree ("identifiantFiscal");


--
-- Name: Societe_rc_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Societe_rc_key" ON public."Societe" USING btree (rc);


--
-- Name: TypePV_nom_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "TypePV_nom_key" ON public."TypePV" USING btree (nom);


--
-- Name: User_email_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "User_email_key" ON public."User" USING btree (email);


--
-- Name: Account Account_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Account"
    ADD CONSTRAINT "Account_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ApprovalComment ApprovalComment_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ApprovalComment"
    ADD CONSTRAINT "ApprovalComment_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Associe Associe_societeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Associe"
    ADD CONSTRAINT "Associe_societeId_fkey" FOREIGN KEY ("societeId") REFERENCES public."Societe"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Document Document_societeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Document"
    ADD CONSTRAINT "Document_societeId_fkey" FOREIGN KEY ("societeId") REFERENCES public."Societe"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: Document Document_typePvId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Document"
    ADD CONSTRAINT "Document_typePvId_fkey" FOREIGN KEY ("typePvId") REFERENCES public."TypePV"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: Gerant Gerant_societeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Gerant"
    ADD CONSTRAINT "Gerant_societeId_fkey" FOREIGN KEY ("societeId") REFERENCES public."Societe"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Notification Notification_recipientId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Notification"
    ADD CONSTRAINT "Notification_recipientId_fkey" FOREIGN KEY ("recipientId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: Notification Notification_senderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Notification"
    ADD CONSTRAINT "Notification_senderId_fkey" FOREIGN KEY ("senderId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: Session Session_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Session"
    ADD CONSTRAINT "Session_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: SocieteUser SocieteUser_societeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."SocieteUser"
    ADD CONSTRAINT "SocieteUser_societeId_fkey" FOREIGN KEY ("societeId") REFERENCES public."Societe"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: SocieteUser SocieteUser_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."SocieteUser"
    ADD CONSTRAINT "SocieteUser_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


--
-- PostgreSQL database dump complete
--


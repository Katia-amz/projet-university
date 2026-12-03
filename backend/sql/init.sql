CREATE TABLE IF NOT EXISTS departments (
    id             SERIAL       PRIMARY KEY,
    slug           VARCHAR(60)  NOT NULL UNIQUE,
    name_en        VARCHAR(150) NOT NULL UNIQUE,
    name_fr        VARCHAR(150) NOT NULL,
    name_ar        VARCHAR(150) NOT NULL,
    description_en TEXT         NOT NULL,
    description_fr TEXT         NOT NULL,
    description_ar TEXT         NOT NULL,
    image_url      VARCHAR(255),
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS announcements (
    id            SERIAL       PRIMARY KEY,
    title         VARCHAR(200) NOT NULL,
    content       TEXT         NOT NULL,
    category      VARCHAR(80)  NOT NULL DEFAULT 'Announcements',
    department_id INTEGER      REFERENCES departments(id) ON DELETE SET NULL,
    published_at  DATE         NOT NULL DEFAULT CURRENT_DATE,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS users (
    id            SERIAL       PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS app_meta (
    key   VARCHAR(50) PRIMARY KEY,
    value TEXT        NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_announcements_published
    ON announcements (published_at DESC, id DESC);

INSERT INTO departments (slug, name_en, name_fr, name_ar, description_en, description_fr, description_ar, image_url) VALUES
 ('mathematics', 'Mathematics', 'Mathématiques', 'الرياضيات',
  'Pure and applied mathematics: algebra, analysis, probability and statistics, with strong links to computer science and engineering.',
  'Mathématiques pures et appliquées : algèbre, analyse, probabilités et statistiques, avec des liens étroits avec l’informatique et l’ingénierie.',
  'رياضيات بحتة وتطبيقية: الجبر والتحليل والاحتمالات والإحصاء، مع روابط وثيقة بالإعلام الآلي والهندسة.',
  NULL),
 ('computer-science', 'Computer Science', 'Informatique', 'الإعلام الآلي',
  'Software development, databases, networks, artificial intelligence and data science, from bachelor''s to master''s level.',
  'Développement logiciel, bases de données, réseaux, intelligence artificielle et science des données, de la licence au master.',
  'تطوير البرمجيات وقواعد البيانات والشبكات والذكاء الاصطناعي وعلوم البيانات، من الليسانس إلى الماستر.',
  NULL),
 ('physics', 'Physics', 'Physique', 'الفيزياء',
  'Classical and modern physics: mechanics, electromagnetism, optics, solid-state physics and materials, with practical laboratory work.',
  'Physique classique et moderne : mécanique, électromagnétisme, optique, physique du solide et matériaux, avec des travaux pratiques en laboratoire.',
  'الفيزياء الكلاسيكية والحديثة: الميكانيك والكهرومغناطيسية والبصريات وفيزياء الجوامد والمواد، مع أعمال تطبيقية في المخبر.',
  NULL),
 ('chemistry', 'Chemistry', 'Chimie', 'الكيمياء',
  'General, organic and analytical chemistry, physical chemistry and materials, with laboratory training and links to industry.',
  'Chimie générale, organique et analytique, chimie physique et matériaux, avec formation en laboratoire et liens avec l’industrie.',
  'الكيمياء العامة والعضوية والتحليلية والفيزيائية والمواد، مع تكوين مخبري وروابط مع الصناعة.',
  NULL),
 ('biology', 'Biology', 'Biologie', 'علم الأحياء',
  'Cell biology, microbiology, biochemistry, genetics and ecology, with fieldwork and laboratory practice.',
  'Biologie cellulaire, microbiologie, biochimie, génétique et écologie, avec travaux de terrain et de laboratoire.',
  'بيولوجيا الخلية والأحياء الدقيقة والكيمياء الحيوية والوراثة والبيئة، مع أعمال ميدانية ومخبرية.',
  NULL),
 ('agronomy', 'Agronomy', 'Agronomie', 'العلوم الفلاحية',
  'Plant production, soil science, food science and sustainable agriculture, with practical training and field visits.',
  'Production végétale, science du sol, sciences alimentaires et agriculture durable, avec formation pratique et visites de terrain.',
  'الإنتاج النباتي وعلوم التربة وعلوم الأغذية والفلاحة المستدامة، مع تكوين تطبيقي وزيارات ميدانية.',
  'images/campus-view.jpg'),
 ('staps', 'Physical Education and Sports Sciences (STAPS)',
  'Sciences et techniques des activités physiques et sportives (STAPS)',
  'علوم وتقنيات النشاطات البدنية والرياضية',
  'Physical and sports education and sports training, combining science, teaching methods and practical sessions.',
  'Éducation physique et sportive et entraînement sportif, alliant science, méthodes d’enseignement et séances pratiques.',
  'التربية البدنية والرياضية والتدريب الرياضي، تجمع بين العلم وطرائق التدريس والحصص التطبيقية.',
  'images/campus-view.jpg')
ON CONFLICT (slug) DO NOTHING;

INSERT INTO announcements (title, content, category, department_id, published_at, created_at, updated_at)
SELECT v.title, v.content, v.category,
       (SELECT id FROM departments WHERE slug = v.dept),
       current_date - v.days, now() - v.days * interval '1 day', now() - v.days * interval '1 day'
FROM (VALUES
 ('Call for applications: short-term mobility programme abroad 2027',
  'The University informs teacher-researchers and doctoral students that the call for applications for the short-term mobility programme abroad is now open. Application files (form, acceptance letter from the host institution and evaluation grid) must be submitted to the Vice-Rectorate for External Relations before 20 December 2026.',
  'Announcements', NULL::varchar, 3),
 ('PhD thesis defence (third cycle): Mathematics',
  'The Department of Mathematics announces the PhD thesis defence of Mr. Yacine Merabet, entitled "Numerical Methods for Partial Differential Equations: Convergence and Applications". The defence is open to the public and will take place on 9 December 2026 at 10:00 in the Faculty of Sciences conference hall.',
  'Events', 'mathematics', 6),
 ('Notice of consultation No. 14/UMBB/2026: purchase of IT equipment',
  'The University is launching a consultation for the purchase of IT equipment for post-graduate training. The specifications are available from the general resources department. Bids must be submitted in a sealed envelope before 14 December 2026 at 12:00.',
  'Announcements', NULL, 10),
 ('Scientific day: artificial intelligence and data processing',
  'The Computer Science department is organising a scientific day on artificial intelligence and data processing. The programme includes keynote talks, presentations of doctoral research and hands-on workshops. Free entry for students and teachers, subject to available seats.',
  'Events', 'computer-science', 15),
 ('Workshop: laboratory safety and good practice',
  'The Department of Chemistry is organising a workshop on laboratory safety and good practice for bachelor''s and master''s students. Attendance is compulsory for students starting practical work this semester. Registration is handled by the department secretariat.',
  'Academic', 'chemistry', 20),
 ('Commemoration of 1 November 1954: cultural programme',
  'To mark the anniversary of the start of the Revolution on 1 November 1954, the University is organising an exhibition, a conference-debate and a ceremony of remembrance. The detailed programme is posted in the faculties and at the central library.',
  'Events', NULL, 26)
) AS v(title, content, category, dept, days)
WHERE NOT EXISTS (SELECT 1 FROM app_meta WHERE key = 'sample_data_loaded');

INSERT INTO app_meta (key, value) VALUES ('sample_data_loaded', now()::text)
ON CONFLICT (key) DO NOTHING;

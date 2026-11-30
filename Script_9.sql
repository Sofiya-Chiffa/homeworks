SELECT version(), current_database(), current_user;

SELECT name, default_version, installed_version
FROM pg_available_extensions
WHERE name = 'vector';

SELECT current_database(), current_user;
CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;

SELECT e.extname, e.extversion, n.nspname AS schema_name
FROM pg_extension AS e
JOIN pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'vector';

GRANT USAGE ON SCHEMA public TO library_owner;

SELECT '[1,2,3]'::public.vector AS example_vector,
       public.vector_dims('[1,2,3]'::public.vector) AS dimensions;

SELECT datname, pg_encoding_to_char(encoding) AS encoding,
       datcollate, datctype
FROM pg_database
WHERE datname = current_database();

SELECT lower('ТЕМПЕРАТУРА') AS lower_text,
       to_tsvector('russian', 'Температура, температуры и температуре') AS lexemes;


SELECT '[1,2,3]'::public.vector AS example_vector,
       public.vector_dims('[1,2,3]'::public.vector) AS dimensions;


SELECT datname, pg_encoding_to_char(encoding) AS encoding,
       datcollate, datctype
FROM pg_database
WHERE datname = current_database();

SELECT lower('ТЕМПЕРАТУРА') AS lower_text,
       to_tsvector('russian', 'Температура, температуры и температуре') AS lexemes;

SELECT current_database(), session_user, current_user;

CREATE SCHEMA search_lab;

CREATE TABLE search_lab.documents (
  id bigint PRIMARY KEY,
  title text NOT NULL,
  category text NOT NULL,
  body text NOT NULL CHECK (btrim(body) <> '')
);

SET search_path TO search_lab, public;

INSERT INTO search_lab.documents (id, title, category, body) VALUES
(1, 'Война и мир. Том 1', 'роман',
 'Роман-эпопея о жизни русского дворянства в эпоху Отечественной войны 1812 года. Судьбы семей Болконских и Ростовых, любовь, честь и смысл истории.'),
(2, 'Война и мир. Том 2', 'роман',
 'Продолжение романа-эпопеи о дворянских семьях и событиях войны 1812 года. Взросление героев, поиск смысла жизни, любовь и разочарования.'),
(3, 'Преступление и наказание', 'роман',
 'Психологический роман о бедном студенте Раскольникове, совершившем убийство и мучимом совестью. Тема нравственного падения и искупления.'),
(4, 'Евгений Онегин', 'поэма',
 'Роман в стихах о светском молодом человеке, его любви к Татьяне, дуэли с Ленским и разочаровании в жизни. Классика русской поэзии.'),
(5, 'Вишневый сад', 'пьеса',
 'Пьеса о разорении дворянского имения и продаже вишнёвого сада. Прощание со старым укладом жизни, перемены в обществе.'),
(6, 'Мастер и Маргарита', 'роман',
 'Мистический роман о дьяволе, посетившем Москву, любви Мастера и Маргариты и романе о Понтии Пилате. Фантастика, сатира и философия.');

INSERT INTO search_lab.documents (id, title, category, body) VALUES
(7, 'Мёртвые души', 'поэма',
 'Поэма о похождениях Чичикова, скупающего души умерших крестьян. Сатира на помещичью Россию и чиновничество.'),
(8, 'Отцы и дети', 'роман',
 'Роман о конфликте поколений, нигилисте Базарове и старшем поколении Кирсановых. Споры о науке, искусстве и любви.'),
(9, 'Лолита', 'роман',
 'Роман о запретной любви и одержимости, написанный от лица Гумберта. Сложная психологическая проза.'),
(10, 'Архипелаг ГУЛАГ', 'историческая проза',
 'Художественно-документальное исследование советских лагерей ГУЛАГ. Свидетельства репрессий, судьбы заключённых.'),
(11, 'Тихий Дон. Том 1', 'роман',
 'Роман-эпопея о донском казачестве, Первой мировой и Гражданской войне. Судьба Григория Мелехова и любовь к Аксинье.'),
(12, 'Анна Каренина', 'роман',
 'Роман о трагической любви замужней Анны к офицеру Вронскому. Тема семьи, долга и страсти в русском обществе.');

SELECT id, title, category, body
FROM search_lab.documents
ORDER BY id;



SELECT id, title, body
FROM search_lab.documents
WHERE body ILIKE '%война%'
ORDER BY id;

SELECT to_tsvector('russian', 'Война, войне и войны') AS document,
plainto_tsquery('russian', 'война любовь') AS query;

ALTER TABLE search_lab.documents
ADD COLUMN search_vector tsvector
GENERATED ALWAYS AS (
to_tsvector('russian', body)
) STORED;
SELECT id, search_vector
FROM search_lab.documents
ORDER BY id;

ALTER TABLE search_lab.documents
ADD COLUMN search_vector tsvector
GENERATED ALWAYS AS (
to_tsvector('russian', body)
) STORED;
SELECT id, search_vector
FROM search_lab.documents
ORDER BY id;

SELECT id, title, body
FROM search_lab.documents
WHERE search_vector @@ plainto_tsquery('russian', 'война')
ORDER BY id;

WITH q AS (
SELECT plainto_tsquery('russian', 'война любовь') AS query)
SELECT d.id, d.title, ts_rank(d.search_vector, q.query) AS rank
FROM search_lab.documents AS d CROSS JOIN q
WHERE d.search_vector @@ q.query
ORDER BY rank DESC, d.id;

CREATE INDEX documents_fts_idx
ON search_lab.documents USING gin (search_vector);
ANALYZE search_lab.documents;


CREATE VIEW search_lab.document_terms AS
SELECT id, unnest(tsvector_to_array(search_vector)) AS term
FROM search_lab.documents;
SELECT id, term
FROM search_lab.document_terms
ORDER BY id, term;


CREATE TABLE search_lab.vocabulary (
pos integer PRIMARY KEY,
term text UNIQUE NOT NULL,
df integer NOT NULL,
idf double precision NOT NULL);

WITH frequencies AS (
SELECT term, count(*) AS df
FROM search_lab.document_terms
GROUP BY term
), corpus AS (
SELECT count(*) AS n FROM search_lab.documents
)
INSERT INTO search_lab.vocabulary (pos, term, df, idf)
SELECT row_number() OVER (ORDER BY term COLLATE "C"),
term, df,
ln((corpus.n + 1.0) / (df + 1.0)) + 1.0
FROM frequencies CROSS JOIN corpus;

SELECT pos, term, df, round(idf::numeric, 3) AS idf
FROM search_lab.vocabulary
ORDER BY pos;
SELECT count(*) AS dimensions FROM search_lab.vocabulary;

CREATE TABLE search_lab.embeddings (
doc_id bigint PRIMARY KEY
REFERENCES search_lab.documents(id),
embedding public.vector NOT NULL);

INSERT INTO search_lab.embeddings (doc_id, embedding)
SELECT d.id,
array_agg(CASE WHEN t.term IS NULL THEN 0 ELSE v.idf end ORDER BY v.pos)::public.vector
FROM search_lab.documents AS d
CROSS JOIN search_lab.vocabulary AS v
LEFT JOIN search_lab.document_terms AS t
ON t.id = d.id AND t.term = v.term
GROUP BY d.id;

SELECT e.doc_id,
	vector_dims(e.embedding) AS dimensions,
	round(vector_norm(e.embedding)::numeric, 3) AS norm
FROM search_lab.embeddings AS e
ORDER BY e.doc_id;
SELECT count(*) AS vectors_count,
	count(DISTINCT vector_dims(embedding)) AS sizes
FROM search_lab.embeddings;


SELECT '[1,0,1]'::public.vector
	<=> '[1,0,1]'::public.vector AS same,
	'[1,0,1]'::public.vector
	<=> '[0,1,0]'::public.vector AS different;

SELECT d.id, d.title, d.category,
	round((1 - (e.embedding <=> q.embedding))::numeric, 3) AS similarity
FROM search_lab.embeddings AS q
CROSS JOIN search_lab.embeddings AS e
JOIN search_lab.documents AS d ON d.id = e.doc_id
WHERE q.doc_id = 1 AND e.doc_id <> q.doc_id
ORDER BY e.embedding <=> q.embedding, d.id
LIMIT 5;

SELECT d.id, d.title,
	round((1 - (e.embedding <=> q.embedding))::numeric, 3) AS similarity
FROM search_lab.embeddings AS q
CROSS JOIN search_lab.embeddings AS e
JOIN search_lab.documents AS d ON d.id = e.doc_id
WHERE q.doc_id = 1 AND e.doc_id <> q.doc_id
AND d.category = 'роман'
ORDER BY e.embedding <=> q.embedding, d.id
LIMIT 5;



CREATE FUNCTION search_lab.similar_documents(
	p_id bigint,
	p_limit integer DEFAULT 5,
	p_category text DEFAULT NULL
)
RETURNS TABLE (id bigint, title text, category text, similarity double precision)
LANGUAGE sql STABLE
AS $$
SELECT d.id, d.title, d.category,
	1 - (e.embedding <=> q.embedding)
FROM search_lab.embeddings AS q
CROSS JOIN search_lab.embeddings AS e
JOIN search_lab.documents AS d ON d.id = e.doc_id
WHERE q.doc_id = p_id AND e.doc_id <> q.doc_id
AND (p_category IS NULL OR d.category = p_category)
ORDER BY e.embedding <=> q.embedding, d.id
LIMIT greatest(1, least(coalesce(p_limit, 5), 50));
$$;

SELECT * FROM search_lab.similar_documents(1);
SELECT * FROM search_lab.similar_documents(
1, 3, 'роман'
);

SELECT * FROM search_lab.similar_documents(1, 3);
SELECT * FROM search_lab.similar_documents(3, 3);
SELECT * FROM search_lab.similar_documents(4, 3);



SELECT to_tsvector('russian', 'Вызывает сонливость') AS a,
	to_tsvector('russian', 'Не вызывает сонливость') AS b,
	tsvector_to_array(to_tsvector('russian',
		'Вызывает сонливость')) =
	tsvector_to_array(to_tsvector('russian',
		'Не вызывает сонливость')) AS same_terms;

SELECT to_tsvector('russian', 'Снижает жар') AS a,
	to_tsvector('russian', 'Уменьшает температуру') AS b;






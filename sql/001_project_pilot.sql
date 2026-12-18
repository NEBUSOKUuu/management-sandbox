-- Generic project record and source index pilot. No live data or credentials.
BEGIN;
CREATE SCHEMA project_pilot;
CREATE TABLE project_pilot.projects (project_id text PRIMARY KEY, name text NOT NULL, purpose text NOT NULL, state text NOT NULL);
CREATE TABLE project_pilot.sources (source_id text PRIMARY KEY, project_id text NOT NULL REFERENCES project_pilot.projects, locator text NOT NULL, version_label text NOT NULL, paragraph_count integer NOT NULL CHECK(paragraph_count>0), character_count integer NOT NULL CHECK(character_count>0));
CREATE TABLE project_pilot.sections (section_id text PRIMARY KEY, source_id text NOT NULL REFERENCES project_pilot.sources, start_paragraph integer NOT NULL CHECK(start_paragraph>0), end_paragraph integer NOT NULL CHECK(end_paragraph>=start_paragraph), start_index integer NOT NULL, end_index integer NOT NULL CHECK(end_index>start_index), category text NOT NULL, owner_scope text NOT NULL, title text NOT NULL, summary text NOT NULL);
CREATE TABLE project_pilot.records (record_id text PRIMARY KEY, project_id text NOT NULL REFERENCES project_pilot.projects, section_id text NOT NULL REFERENCES project_pilot.sections, kind text NOT NULL CHECK(kind IN ('decision','fact','proposal','open','action','constraint')), status text NOT NULL CHECK(status IN ('current','historical','candidate','unverified')), statement text NOT NULL);
CREATE INDEX records_project_status_kind_idx ON project_pilot.records(project_id,status,kind);
CREATE INDEX sections_source_category_idx ON project_pilot.sections(source_id,category);
CREATE VIEW project_pilot.resume_view AS SELECT p.project_id,p.name,p.purpose,p.state,r.record_id,r.kind,r.status,r.statement,r.section_id FROM project_pilot.projects p JOIN project_pilot.records r USING(project_id) WHERE r.status IN ('current','unverified');
CREATE VIEW project_pilot.evidence_view AS SELECT r.record_id,r.project_id,s.category,s.title,s.start_paragraph,s.end_paragraph,s.start_index,s.end_index,o.locator,o.version_label FROM project_pilot.records r JOIN project_pilot.sections s USING(section_id) JOIN project_pilot.sources o USING(source_id);
COMMIT;

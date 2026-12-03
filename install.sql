-- install.sql
-- Rebuilds the whole database from scratch. Run it from the repo folder.
-- @@ means "relative to this file", so it finds the scripts in sql/.
-- Each part of the ROADMAP adds its own line below.

@@sql/00_drop_all.sql
@@sql/01_parent_tables.sql
@@sql/02_child_tables.sql
@@sql/03_indexes.sql
@@sql/04_triggers_row.sql
@@sql/05_function_procedure.sql
@@sql/06_sample_data.sql
@@sql/07_views.sql
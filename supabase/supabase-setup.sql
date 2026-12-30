-- 1. Turn on vector search
create extension if not exists vector;

-- 2. The table that holds the chunks
create table documents (
  id bigserial primary key,
  content text,
  metadata jsonb,
  embedding vector(3072)
);

-- 3. The search function that n8n calls
create function match_documents (
  query_embedding vector(3072),
  match_count int default null,
  filter jsonb default '{}'
) returns table (
  id bigint,
  content text,
  metadata jsonb,
  similarity float
)
language plpgsql
as $$
#variable_conflict use_column
begin
  return query
  select
    id,
    content,
    metadata,
    1 - (documents.embedding <=> query_embedding) as similarity
  from documents
  where metadata @> filter
  order by documents.embedding <=> query_embedding
  limit match_count;
end;
$$;

-- 4. Keep the table private, and let n8n's secret key use it
alter table documents enable row level security;
grant select, insert, update, delete on documents to service_role;
grant usage, select on sequence documents_id_seq to service_role;
grant execute on function match_documents to service_role;

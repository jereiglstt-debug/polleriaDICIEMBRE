-- Pollería Jireh: tablas, reglas de acceso y cortes iniciales.
-- Pegá todo esto en Supabase → SQL Editor → New query → Run. Se puede correr más de una vez sin romper nada.

-- 1. Tablas (cada fila guarda su registro en la columna doc)
create table if not exists public.products  (id text primary key, doc jsonb not null, updated_at timestamptz not null default now());
create table if not exists public.sales     (id text primary key, doc jsonb not null, updated_at timestamptz not null default now());
create table if not exists public.gastos    (id text primary key, doc jsonb not null, updated_at timestamptz not null default now());
create table if not exists public.cierres   (id text primary key, doc jsonb not null, updated_at timestamptz not null default now());
create table if not exists public.despostes (id text primary key, doc jsonb not null, updated_at timestamptz not null default now());

create index if not exists sales_month_idx  on public.sales  ((doc->>'month'));
create index if not exists gastos_month_idx on public.gastos ((doc->>'month'));

-- 2. Solo usuarios con sesión iniciada (vos y tus cajeros) pueden leer y escribir
do $$
declare t text;
begin
  foreach t in array array['products','sales','gastos','cierres','despostes'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists equipo on public.%I', t);
    execute format('create policy equipo on public.%I for all to authenticated using (true) with check (true)', t);
    execute format('revoke all on public.%I from anon', t);
    execute format('grant select, insert, update, delete on public.%I to authenticated', t);
  end loop;
end $$;

-- 3. Cambios de stock seguros aunque dos cajeros vendan al mismo tiempo
create or replace function public.adjust_stock(p_id text, p_delta numeric)
returns void language sql security invoker set search_path = public as $$
  update public.products
     set doc = jsonb_set(doc, '{stock}', to_jsonb(round(coalesce((doc->>'stock')::numeric, 0) + p_delta, 3))),
         updated_at = now()
   where id = p_id;
$$;

create or replace function public.patch_doc(p_table text, p_id text, p_patch jsonb)
returns void language plpgsql security invoker set search_path = public as $$
begin
  if p_table not in ('products','sales','gastos','cierres','despostes') then
    raise exception 'tabla no permitida';
  end if;
  execute format('update public.%I set doc = doc || $1, updated_at = now() where id = $2', p_table) using p_patch, p_id;
end $$;

revoke all on function public.adjust_stock(text, numeric) from public, anon;
revoke all on function public.patch_doc(text, text, jsonb) from public, anon;
grant execute on function public.adjust_stock(text, numeric) to authenticated;
grant execute on function public.patch_doc(text, text, jsonb) to authenticated;

-- 4. Actualización en vivo entre aparatos
do $$
declare t text;
begin
  foreach t in array array['products','sales','gastos','cierres','despostes'] loop
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;

-- 5. Cortes de la pollería (precios de EJEMPLO: corregilos desde la app en Stock)
insert into public.products (id, doc) values
  ('caja',      '{"id":"caja","name":"Pollo en caja (cámara)","area":"polleria","unit":"kg","raw":true,"kgCaja":20,"price":0,"cost":3600,"stock":0,"min":0}'),
  ('milanesa',  '{"id":"milanesa","name":"Milanesa de pollo","area":"polleria","unit":"kg","raw":false,"price":9500,"cost":0,"stock":0,"min":3}'),
  ('pechuga',   '{"id":"pechuga","name":"Pechuga","area":"polleria","unit":"kg","raw":false,"price":8200,"cost":0,"stock":0,"min":3}'),
  ('patamuslo', '{"id":"patamuslo","name":"Patamuslo","area":"polleria","unit":"kg","raw":false,"price":5200,"cost":0,"stock":0,"min":3}'),
  ('alitas',    '{"id":"alitas","name":"Alitas","area":"polleria","unit":"kg","raw":false,"price":3800,"cost":0,"stock":0,"min":2}'),
  ('bife',      '{"id":"bife","name":"Bife de pollo","area":"polleria","unit":"kg","raw":false,"price":9000,"cost":0,"stock":0,"min":2}'),
  ('molido',    '{"id":"molido","name":"Pollo molido","area":"polleria","unit":"kg","raw":false,"price":6500,"cost":0,"stock":0,"min":2}'),
  ('puchero',   '{"id":"puchero","name":"Puchero canino","area":"polleria","unit":"kg","raw":false,"price":1200,"cost":0,"stock":0,"min":1}')
on conflict (id) do nothing;

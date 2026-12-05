# Pollería Jireh: cómo subirla a la web

## 1. Supabase (la base de datos)
1. Entrá a supabase.com y creá un proyecto nuevo (o usá uno que ya tengas).
2. **SQL Editor → New query**: pegá todo el contenido de `schema.sql` y tocá **Run**. Esto crea las tablas, las reglas de acceso y los cortes de la pollería.
3. **Authentication → Sign In / Providers**: dejá activado **Email** y **desactivá "Allow new users to sign up"**. Así nadie de afuera puede crearse una cuenta.
4. **Authentication → Users → Add user → Create new user**: creá un usuario para vos y otro para cada cajero (email + contraseña, con "Auto Confirm User" tildado).
5. **Project Settings → API** (o "Data API" / "API Keys"): copiá la **Project URL** y la **anon public key** (o "publishable key").

## 2. config.js
Abrí `web/config.js` con el Bloc de notas y pegá esos dos datos entre las comillas. No uses nunca la "service_role key" ni la "secret key".

## 3. Cloudflare Pages (la página)
1. En dash.cloudflare.com: **Workers & Pages → Create → Pages → Upload assets** (si te muestra Workers, buscá el enlace "Get started" de Pages).
2. Nombre del proyecto: `polleria-jireh`.
3. Arrastrá la carpeta **web** (solo trae `index.html` y `config.js`) y tocá **Deploy**.
4. Te queda una dirección tipo `https://polleria-jireh.pages.dev`. Abrila en el celular o la compu de la caja y entrá con tu usuario.

Para actualizar la página más adelante: en el proyecto de Cloudflare, **Create deployment** y volvé a subir la carpeta `web`.

## Bueno saber
- Si `config.js` queda vacío, la página abre en "modo prueba" y guarda los datos solo en ese aparato.
- Las ventas, los cierres y el stock quedan guardados en Supabase. Podés verlos en **Table Editor**.
- En el plan gratuito, Supabase pausa los proyectos que pasan una semana sin uso. Si se usa todos los días, no pasa.

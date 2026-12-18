# auth-service

Service d'authentification de Savoir+ — inscription, connexion, JWT.

## Ports & configuration
- Port local : **8081**
- Base : Supabase (`savoirplus_auth`) — variable `DB_URL` / `DB_USER` / `DB_PASSWORD`
- Flyway : `src/main/resources/db/migration/V1__init.sql`
- JWT : signature HS256, `sub` + `role` (jamais la classe — voir `architecture-schemas.md`)

## Commandes
```bash
./mvnw compile
./mvnw test
./mvnw spring-boot:run
```
Secret JWT à définir via `JWT_SECRET` (env var).

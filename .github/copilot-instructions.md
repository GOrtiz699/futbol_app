# Reglas del proyecto (acordadas con el comité, NO modificar)

## Stack
- Flutter. Cliente HTTP: Dio, con configuración centralizada en core/network/dio_client.dart (baseUrl, header X-Auth-Token, timeouts).
- Navegación: Navigator.push (imperativa). No usar go_router ni Navigator 2.0.
- UI asíncrona: FutureBuilder con los tres estados: cargando, error y datos. No usar Provider, Bloc, Riverpod ni GetX.
- Arquitectura: Clean Architecture con vertical slicing. Código agrupado por feature en lib/features/<feature>/{data,domain,presentation}.

## API
- football-data.org v4, base https://api.football-data.org/v4
- Partidos por fecha: GET /matches?dateFrom=YYYY-MM-DD&dateTo=YYYY-MM-DD (dateTo es exclusivo: para un día, usar el día siguiente)
- Detalle: GET /matches/{id}
- Auth: header X-Auth-Token. La key viene de String.fromEnvironment('API_KEY'). Nunca hardcodearla.
- Free tier: 10 req/min. Manejar 429 (límite), 403 (competición no disponible) y 401 (key inválida).
- Los campos de marcador pueden ser null (partidos programados). Las fechas llegan en UTC: convertir con toLocal().

## Convenciones
- Los modelos (data) extienden o mapean a entidades (domain). La presentación solo conoce entidades.
- El Future del FutureBuilder se guarda en el State (initState), nunca se crea dentro de build().
- Todo criterio de aceptación debe tener un test que lo verifique. Los tests mockean el repositorio o el datasource con mocktail, sin llamadas reales.
- Código y comentarios en español, nombres de clases y variables en inglés.
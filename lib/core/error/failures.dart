class Failure implements Exception {
  const Failure(this.message);

  final String message;

  const Failure.invalidApiKey() : message = 'La clave de API no es válida.';

  const Failure.competitionUnavailable()
    : message = 'La competición no está disponible con tu clave de API actual.';

  const Failure.rateLimit()
    : message =
          'Se excedió el límite de solicitudes. Inténtalo nuevamente más tarde.';

  const Failure.timeout()
    : message = 'La solicitud tardó demasiado tiempo. Inténtalo nuevamente.';

  const Failure.network()
    : message = 'No se pudo conectar con el servicio. Verifica tu conexión.';

  const Failure.invalidResponse()
    : message =
          'La información recibida del servicio no tiene un formato válido.';

  const Failure.server()
    : message =
          'No se pudo obtener la información del servicio. Inténtalo nuevamente.';

  @override
  String toString() => message;
}

enum Rol {
  andinista,
  rescatista;

  String get titulo {
    switch (this) {
      case Rol.andinista:
        return 'Andinista';
      case Rol.rescatista:
        return 'Rescatista';
    }
  }

  String get descripcion {
    switch (this) {
      case Rol.andinista:
        return 'Envío de ubicación\ny alerta de caída';
      case Rol.rescatista:
        return 'Mapa en tiempo real\ny chat de guardia';
    }
  }
}
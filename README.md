# InstaF1 - Frontend (Flutter)

Cliente en Flutter para **InstaF1**, la red social de Fórmula 1. Se comunica con la API de Spring Boot para mostrar el feed en tiempo real, permitir subir publicaciones, dar likes y comentar.

### APK de la App
Puedes encontrar la última versión compilada lista para instalar en:
`build/app/outputs/flutter-apk/app-release.apk`

---

### Detalles del diseño y funcionalidades
* **Estilo F1:** Tarjetas de publicaciones con colores dinámicos según la escudería elegida.
* **Feed dinámico:** El post más reciente aparece arriba del todo en tamaño grande (16:9) con un indicador de "Novedad".
* **Rango de usuarios:** En las publicaciones y comentarios se muestran etiquetas junto al nombre si eres administrador (`ADM` en rojo) o moderador (`MOD` en naranja).
* **Alertas del paddock:** Barra de entrada de texto rápida para redactar avisos del paddock (sanciones, abandonos, etc.) con iconos dinámicos (`⚠️` o `🏁`).
* **Snackbars personalizados:** Avisos de sistema con estilo retro de F1 (fuente monoespaciada y colores de carrera).
* **Validación de datos:** Control en el registro de usuarios (contraseñas seguras y correo con formato válido).

### Tecnologías utilizadas
* **Flutter & Dart**
* **HTTP** para la comunicación con la API.
* **Shared Preferences** para mantener abierta la sesión del usuario.
* **File Picker** para seleccionar fotos del dispositivo al publicar.

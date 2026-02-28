# 🎯 Adivina el Número

Aplicación desarrollada en **Flutter** donde el usuario debe adivinar un número secreto generado aleatoriamente.

---

## 📱 Descripción del Proyecto

El juego consiste en adivinar un número dentro de un rango determinado antes de que se agoten los intentos disponibles.

El sistema proporciona pistas indicando si el número es mayor o menor, muestra el historial de intentos y guarda el récord del jugador.

---

## 🚀 Funcionalidades Implementadas

### ✅ 1. Número Aleatorio

* Se genera automáticamente al iniciar cada partida.
* Rango normal: 1 – 50
* Modo difícil: 1 – 200

### ✅ 2. Sistema de Intentos

* Modo normal: 7 intentos
* Modo difícil: 4 intentos
* Barra de progreso visual que cambia de color según los intentos restantes.

### ✅ 3. Mensajes Dinámicos

* Indica si el número es mayor o menor.
* Mensaje de victoria o derrota.
* Frases iniciales dinámicas.

### ✅ 4. Historial de Intentos

* Muestra todos los números ingresados.
* Colores:

  * Azul → Número menor
  * Rojo → Número mayor
  * Verde → Correcto

### ✅ 5. Sistema de Récord

* Guarda el menor número de intentos usando `shared_preferences`.
* El récord permanece incluso si se cierra la aplicación.

### ✅ 6. Botón "Nuevo Juego"

* Reinicia completamente la partida.
* Genera un nuevo número secreto.

### ✅ 7. Mejora de Experiencia de Usuario

* El campo de texto mantiene el foco automáticamente.
* No es necesario volver a tocar el campo para escribir otro número.
* Limpieza automática del input después de cada intento.

### ✅ 8. Pista Opcional

* Permite saber si el número es PAR o IMPAR.
* Solo se puede usar una vez por partida.

---

## 🎨 Diseño

* Tema principal: Morado (Deep Purple)
* Gradiente de fondo moderno
* Botones con texto blanco
* Interfaz limpia y organizada

---

## 🛠 Tecnologías Utilizadas

* Flutter
* Dart
* shared_preferences

---

## ▶ Cómo Ejecutar el Proyecto

1. Clonar el repositorio
2. Ejecutar:

```
flutter pub get
flutter run
```

En Windows es necesario activar el **Modo Desarrollador** si aparece un error relacionado con symlinks.

---

## 👨‍💻 Autor

**By: Jhon Elmer**

---

## 📌 Posibles Mejoras Futuras

* Sistema de ranking Top 5
* Animaciones al ganar o perder
* Efectos visuales adicionales
* Sonidos opcionales

---

Proyecto desarrollado con fines académicos y prácticos para fortalecer el manejo de estado, almacenamiento local y diseño de interfaces en Flutter.

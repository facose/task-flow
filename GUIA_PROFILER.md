# Guía: Pruebas Dinámicas con Android Studio Profiler

## Preparación

1. La app debe estar corriendo en modo **profile**: `flutter run --profile`
2. Abrir Android Studio Profiler: **View → Tool Windows → Profiler** (Alt+6)
3. Seleccionar proceso: **com.example.task_flow**

---

## 1. Análisis de CPU

### Objetivo: Detectar procesos sospechosos o uso anormal de CPU

### Pasos:
1. En el Profiler, haz clic en la sección **CPU**
2. Haz clic en **Record** (botón de grabar)
3. Realiza las siguientes acciones en la app:
   - Login/registro de usuario
   - Crear 3-5 proyectos
   - Crear 5-10 tareas en cada proyecto
   - Marcar tareas como completadas
   - Editar y eliminar proyectos
4. Después de 1-2 minutos, haz clic en **Stop**

### Qué buscar:
- ✅ **CPU en reposo**: 5-15% (normal)
- ✅ **Durante operaciones**: 15-30% (aceptable)
- ❌ **CPU constante >50%**: Posible proceso malicioso en segundo plano
- ❌ **Picos inesperados**: Comportamiento anómalo

### Captura de pantalla:
- Guarda el gráfico de CPU usage
- Anota los valores máximos y promedio

---

## 2. Análisis de Memoria

### Objetivo: Detectar memory leaks o uso excesivo de memoria

### Pasos:
1. En el Profiler, haz clic en la sección **Memory**
2. Observa el gráfico de memoria en tiempo real
3. Realiza estas acciones:
   - Navega entre pestañas (Proyectos → Tareas → Perfil)
   - Crea y elimina proyectos (10 veces)
   - Abre y cierra detalles de proyectos (varias veces)
4. Haz clic en **Force garbage collection** (ícono de basurero)
5. Observa si la memoria baja después del GC

### Qué buscar:
- ✅ **Memoria base**: 100-200 MB (normal para Flutter)
- ✅ **Memoria con datos**: +20-50 MB (aceptable)
- ✅ **Después de GC**: Debe bajar significativamente
- ❌ **Memoria creciente continua**: Memory leak
- ❌ **No baja después de GC**: Objetos retenidos incorrectamente

### Captura de pantalla:
- Antes y después de Force GC
- Gráfico completo de la sesión

---

## 3. Análisis de Red

### Objetivo: Verificar comunicación HTTPS y detectar conexiones sospechosas

### Pasos:
1. En el Profiler, haz clic en la sección **Network**
2. Realiza estas operaciones:
   - Login/registro
   - Crear proyecto (observa el POST a Firestore)
   - Listar proyectos (observa el GET)
   - Crear tareas
   - Actualizar tareas
3. Examina cada conexión haciendo clic en ella

### Qué buscar:
- ✅ **Destinos**: Solo *.googleapis.com, *.firebaseapp.com
- ✅ **Protocolo**: HTTPS (candado verde)
- ✅ **Tamaño**: Razonable (< 100 KB por request típico)
- ❌ **HTTP sin cifrar**: Datos expuestos
- ❌ **Dominios desconocidos**: Posible exfiltración de datos
- ❌ **Requests a IPs directas**: Sospechoso

### Endpoints esperados:
```
firebaseauth.googleapis.com       (Login/registro)
firestore.googleapis.com           (CRUD de datos)
identitytoolkit.googleapis.com     (Token refresh)
```

### Captura de pantalla:
- Lista de conexiones
- Detalle de 2-3 requests mostrando HTTPS

---

## 4. Análisis de Energía (Battery)

### Objetivo: Detectar consumo anormal de batería

### Pasos:
1. En el Profiler, haz clic en la sección **Energy**
2. Usa la app normalmente por 5 minutos
3. Deja la app en reposo (sin interacción) por 2 minutos

### Qué buscar:
- ✅ **En uso activo**: Consumo moderado
- ✅ **En reposo**: Consumo mínimo o nulo
- ❌ **Consumo alto en reposo**: Proceso en segundo plano no deseado
- ❌ **GPS/Location activo**: No debería estar (no lo usamos)
- ❌ **Wake locks**: Previene que el dispositivo duerma

---

## 5. Pruebas de Comportamiento Anómalo

### Prueba 1: Desconexión de Internet
**Pasos:**
1. Con la app abierta, desactiva WiFi y datos móviles en el emulador
2. Intenta crear un proyecto
3. Observa el comportamiento
4. Reactiva internet
5. Verifica que la operación se sincronice

**Resultado esperado:**
- ✅ App no crashea
- ✅ Muestra mensaje de error apropiado o queda pendiente
- ✅ Se sincroniza al restaurar conexión

### Prueba 2: Rotación de Pantalla
**Pasos:**
1. Abre un formulario (crear proyecto)
2. Escribe algo en los campos
3. Rota la pantalla (Ctrl+F11 o Ctrl+F12)
4. Verifica que los datos se mantengan

**Resultado esperado:**
- ✅ Datos no se pierden
- ✅ Layout se adapta correctamente
- ✅ No hay crashes

### Prueba 3: Multitarea
**Pasos:**
1. Abre la app y un formulario
2. Presiona Home (minimiza la app)
3. Espera 30 segundos
4. Reabre la app

**Resultado esperado:**
- ✅ App restaura estado
- ✅ Sesión sigue activa
- ✅ Datos no se pierden

### Prueba 4: Campos de Texto Maliciosos
**Pasos:**
Intenta ingresar estos valores en los campos:
```
<script>alert('XSS')</script>
' OR '1'='1
../../etc/passwd
${7*7}
```

**Resultado esperado:**
- ✅ Se muestran como texto plano (no se ejecutan)
- ✅ No hay crashes
- ✅ Datos se guardan sin problemas en Firestore

---

## 6. Checklist de Verificación

### Seguridad en Comunicaciones
- [ ] Todas las conexiones usan HTTPS
- [ ] No hay conexiones a dominios desconocidos
- [ ] Certificados SSL válidos
- [ ] No se envían datos en query strings

### Gestión de Sesión
- [ ] Sesión persiste correctamente
- [ ] Logout elimina tokens
- [ ] No hay tokens en logs
- [ ] Refresh de tokens funciona

### Fugas de Datos
- [ ] No hay prints con datos sensibles
- [ ] No se guarda contraseña en plain text
- [ ] No hay datos en caché sin cifrar
- [ ] Logs limpios (sin información sensible)

### Rendimiento
- [ ] CPU < 30% en uso normal
- [ ] Memoria estable (no crece indefinidamente)
- [ ] Red: solo tráfico Firebase
- [ ] Batería: consumo razonable

---

## 7. Capturas Requeridas

Para el informe, necesitas capturas de:

1. **CPU Profiler**: Gráfico mostrando uso normal
2. **Memory Profiler**: Antes y después de GC
3. **Network Profiler**: Lista de conexiones HTTPS
4. **Network Detail**: Detalle de un request mostrando HTTPS
5. **Logcat**: Sin errores ni warnings críticos

---

## 8. Comandos Útiles

### Ver logs en tiempo real:
```bash
flutter logs
```

### Filtrar logs de seguridad:
```bash
adb logcat | findstr "auth\|security\|error"
```

### Inspeccionar APK:
```bash
cd build/app/outputs/flutter-apk
# Analizar con MobSF o herramienta similar
```

---

## Conclusiones Esperadas

Si todo está correcto, deberías observar:

✅ **CPU**: Uso moderado, sin picos anormales
✅ **Memoria**: Sin leaks, baja después de GC
✅ **Red**: Solo HTTPS a Firebase, sin fugas
✅ **Batería**: Consumo razonable
✅ **Comportamiento**: Estable ante errores de red y rotación
✅ **Validaciones**: Entrada maliciosa tratada como texto

❌ **Banderas rojas** (no deberías ver esto):
- Conexiones HTTP sin cifrar
- Dominios desconocidos
- Memory leaks
- CPU alta en reposo
- Crashes al rotar pantalla
- Datos sensibles en logs

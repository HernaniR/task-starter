# task-starter (MVP v0.1)

Minimal CLI to start short focus sessions (12-minute blocks) — PowerShell (Windows)

## Objetivo
Herramienta mínima para arrancar tareas con entrada guiada, registro y temporizador.

## Estructura

task-starter/
├── src/
│   └── task-starter.ps1
├── data/
│   └── log.txt
├── .gitignore
└── README.md

## Requisitos
- Windows
- PowerShell 5+ (integrado)
- Sin dependencias externas

## Uso
Desde PowerShell, abre el directorio raíz y lanza el script:

```powershell
# Si tu ejecución está restringida puedes lanzar con:
powershell -ExecutionPolicy Bypass -File .\src\task-starter.ps1

# O desde PowerShell ya abierto en la carpeta del proyecto:
.\src\task-starter.ps1
```

## Pruebas (automáticas)

He añadido una prueba mínima y un runner bajo `tests/` para comprobar el modo no interactivo. El script principal ahora soporta un modo `-RunOnce` pensado para ejecutar una sola entrada desde la línea de comandos (útil para tests/CI), y permite ajustar la duración del temporizador con `-SleepSeconds`.

Ejecuta las pruebas desde PowerShell en la raíz del proyecto:

```powershell
# Ejecutar el runner de pruebas
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\run-tests.ps1
```

La prueba `test-01-runonce.ps1` copia una copia del script a un directorio temporal, ejecuta una escritura no interactiva y valida que la entrada aparezca en `data/log.txt`.

El script pedirá:
- Nombre de la tarea
- Tipo: Nueva (N) o Retomada (R)
- Acción mínima inmediata

Se guardará en `data/log.txt` una línea por ejecución con el formato:

```
YYYY-MM-DD HH:mm:ss | TAREA | TIPO | ACCIÓN
```

Acabado el temporizador de 12 minutos, podrás elegir continuar (C) o parar (P).

## Licencia
Proyecto ligero para uso personal. Puedes publicarlo o modificarlo como prefieras.

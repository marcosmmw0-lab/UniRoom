@echo off
REM ============================================================
REM  UniRoom - prepara el proyecto Flutter (Windows)
REM  Doble clic en este archivo, o desde la terminal:
REM     preparar_proyecto.bat
REM ============================================================
cd /d "%~dp0"
echo.
echo  [1/3] Creando carpetas de Android, iOS y Web (no borra tu codigo)...
call flutter create --project-name universidad_ti --org com.uniroom --platforms=android,ios,web .
echo.
echo  [2/3] Descargando dependencias...
call flutter pub get
echo.
echo  [3/3] Listo. Conecta tu celular Android (o abre un emulador) y ejecuta:
echo        flutter run
echo.
pause

@echo off
setlocal
cd /d "%~dp0"

set "TOMCAT_HOME=%~dp0..\.."
if not exist "%TOMCAT_HOME%\lib\servlet-api.jar" (
  echo Could not find Tomcat lib at "%TOMCAT_HOME%\lib". Adjust TOMCAT_HOME in compile.bat.
  exit /b 1
)

if not exist "WEB-INF\lib\sqlite-jdbc.jar" (
  echo Missing WEB-INF\lib\sqlite-jdbc.jar — place the Xerial SQLite JDBC jar there.
  exit /b 1
)

if not exist "WEB-INF\classes" mkdir "WEB-INF\classes"
if not exist "build" mkdir "build"

dir /s /b "src\*.java" > "build\sources.txt"
findstr /r "." "build\sources.txt" >nul
if errorlevel 1 (
  echo No Java sources under src\
  exit /b 1
)

set "CP=%TOMCAT_HOME%\lib\*;%~dp0WEB-INF\lib\sqlite-jdbc.jar"
javac -encoding UTF-8 -source 1.8 -target 1.8 -d "WEB-INF\classes" -cp "%CP%" @"build\sources.txt"
if errorlevel 1 (
  echo javac failed.
  exit /b 1
)

echo Build succeeded. Output: WEB-INF\classes
echo Restart Tomcat or reload the TTUUDD application to pick up changes.
exit /b 0

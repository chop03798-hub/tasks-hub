@echo off
REM ============================================
REM Deploy Supabase Edge Functions
REM ============================================

echo.
echo ========================================
echo   Deploying Supabase Edge Functions
echo ========================================
echo.

REM Check if Supabase CLI is installed
where supabase >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Supabase CLI is not installed.
    echo.
    echo Please install it first:
    echo   npm install -g supabase
    echo.
    echo Or download from: https://supabase.com/docs/guides/cli
    pause
    exit /b 1
)

echo [1/4] Checking Supabase CLI version...
supabase --version
echo.

echo [2/4] Linking to Supabase project...
supabase link --project-ref ptlswygwkhccvtptlbfg
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Failed to link to Supabase project.
    echo Please check your credentials and try again.
    pause
    exit /b 1
)
echo.

echo [3/4] Setting edge function secrets...
echo Setting SUPABASE_URL...
supabase secrets set SUPABASE_URL=https://ptlswygwkhccvtptlbfg.supabase.co

echo Setting SUPABASE_ANON_KEY...
supabase secrets set SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB0bHN3eWd3a2hjY3Z0cHRsYmZnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkxMzMxNjgsImV4cCI6MjA5NDcwOTE2OH0.QWO2pBdVNCNnLyhkVz_c24vgyV1Xt9FLD1JAxa9O5Qc

echo Setting MASTER_ADMIN_EMAIL...
supabase secrets set MASTER_ADMIN_EMAIL=admin@trygc.com

echo.
echo [NOTE] SUPABASE_SERVICE_ROLE_KEY must be set manually for security.
echo Please run this command with your service role key:
echo   supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here
echo.
echo You can find your service role key at:
echo   https://supabase.com/dashboard/project/ptlswygwkhccvtptlbfg/settings/api
echo.
pause

echo [4/4] Deploying admin-users edge function...
supabase functions deploy admin-users --no-verify-jwt
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Failed to deploy edge function.
    pause
    exit /b 1
)
echo.

echo ========================================
echo   Deployment Complete!
echo ========================================
echo.
echo Edge function 'admin-users' has been deployed.
echo.
echo IMPORTANT: Don't forget to set SUPABASE_SERVICE_ROLE_KEY:
echo   supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your_key
echo.
echo You can test the function at:
echo   https://ptlswygwkhccvtptlbfg.supabase.co/functions/v1/admin-users
echo.
pause

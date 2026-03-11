# Launch Aspire Dashboard

Starts the .NET Aspire orchestration host and opens the dashboard in the browser.

> **Project-specific:** This command assumes a launch script exists in the project root.
> Customize the script path below to match your project.

Run the launch script using the Bash tool:

```bash
# Windows
powershell -ExecutionPolicy Bypass -File ./scripts/aspire-run.ps1

# Mac/Linux
bash ./scripts/aspire-run.sh
```

Wait for output and inform the user of any errors or the dashboard URL once launched.
If Docker Desktop is required, check that it is running first before launching.

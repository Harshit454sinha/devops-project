# GitHub Webhook Configuration Guide

Configure GitHub to automatically trigger Jenkins pipeline on every push.

---

## Prerequisites

- Jenkins server running and accessible via public IP or domain
- Jenkins GitHub plugin installed
- A Jenkins pipeline job created (see JENKINS_SETUP.md)
- Port 8080 open in firewall/security group

---

## Step 1: Configure Jenkins for GitHub Webhooks

### Option A: Using GitHub Hook Trigger (Simpler)

1. Open your Jenkins job: `devops-cicd-pipeline`
2. Click **Configure**
3. Under **Build Triggers**, check:
   - **GitHub hook trigger for GITScm polling**
4. Click **Save**

### Option B: Using GitHub Plugin (Recommended)

1. **Manage Jenkins → Configure System**
2. Find **GitHub** section
3. Click **Add GitHub Server**
4. Name: `GitHub`
5. API URL: `https://api.github.com`
6. Credentials: Add your GitHub PAT (Personal Access Token)
7. Check **Manage hooks**
8. Save

---

## Step 2: Configure Webhook in GitHub Repository

1. Go to your GitHub repository
2. Click **Settings** → **Webhooks** → **Add webhook**

3. Fill in the form:

| Field | Value |
|-------|-------|
| Payload URL | `http://<JENKINS_PUBLIC_IP>:8080/github-webhook/` |
| Content type | `application/json` |
| Secret | (optional) Leave blank for learning |
| SSL verification | Disable (if using HTTP, not HTTPS) |
| Events | **Just the push event** |
| Active | Checked |

4. Click **Add webhook**

---

## Step 3: Verify Webhook Delivery

1. In GitHub → Settings → Webhooks → Click your webhook
2. Scroll to **Recent Deliveries**
3. You should see delivery attempts with green checkmarks (200 response)

If you see red X (failed):
- Check Jenkins is running: `sudo systemctl status jenkins`
- Check port 8080 is open in security group
- Verify payload URL ends with `/github-webhook/`

---

## Step 4: Test the Webhook

```bash
# Make a small change and push
echo "# Webhook test" >> README.md
git add README.md
git commit -m "test: trigger Jenkins webhook"
git push origin main
```

1. Go to Jenkins dashboard
2. You should see a new build triggered automatically
3. Click the build number to view progress

---

## Webhook Payload (What GitHub Sends)

When you push code, GitHub sends a JSON payload like:

```json
{
  "ref": "refs/heads/main",
  "repository": {
    "name": "devops-cicd-project",
    "full_name": "username/devops-cicd-project"
  },
  "pusher": {
    "name": "your-username"
  }
}
```

Jenkins receives this and starts the pipeline defined in `Jenkinsfile`.

---

## Troubleshooting

| Problem | Solution |
|---------|----------|
| Webhook returns 403 | Check Jenkins CSRF settings; use `/github-webhook/` URL |
| Webhook returns connection refused | Open port 8080; verify Jenkins is running |
| Build not triggered | Enable "GitHub hook trigger" in job config |
| Build triggered but fails at checkout | Add GitHub credentials in Jenkins |
| HTTPS required by GitHub | Use ngrok for local Jenkins: `ngrok http 8080` |

### Using ngrok for Local Jenkins (Development)

```bash
# Install ngrok
curl -s https://ngrok-agent.s3.amazonaws.com/ngrok.asc | sudo tee /etc/apt/trusted.gpg.d/ngrok.asc
echo "deb https://ngrok-agent.s3.amazonaws.com buster main" | sudo tee /etc/apt/sources.list.d/ngrok.list
sudo apt update && sudo apt install ngrok

# Expose Jenkins
ngrok http 8080

# Use the ngrok URL in GitHub webhook:
# https://abc123.ngrok.io/github-webhook/
```

---

## Security Best Practices (For Production)

- Use HTTPS for Jenkins (install SSL certificate)
- Set a webhook secret and validate it in Jenkins
- Restrict webhook to specific branches
- Use GitHub deploy keys instead of PAT where possible
- Enable Jenkins authorization and authentication

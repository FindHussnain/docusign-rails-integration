# 📜 DocuSign Rails Integration

## 📌 Requirements
- **Ruby**: `>= 3.0`
- **Rails**: `~> 7.2.2`
- **Bundler**: `>= 2.0`
- **SQLite3**
- **DocuSign Developer Account**
- **Ngrok** (for local webhook testing)

---

## 🏗 Installation

### Clone the Repository
```sh
git clone https://github.com/your-repo/docusign-rails.git
cd docusign-rails
```
### Install Dependencies
```sh 
bundle install
```

### Setup Database
```sh
rails db:create db:migrate
```

### Create & Set Up Environment Variables
touch .env
```sh
DOCUSIGN_CLIENT_ID=your_client_id
DOCUSIGN_USER_ID=your_user_id
DOCUSIGN_ACCOUNT_ID=your_account_id
DOCUSIGN_PRIVATE_KEY="-----BEGIN RSA PRIVATE KEY-----
your_private_key
-----END RSA PRIVATE KEY-----"
DOCUSIGN_BASE_URL=https://demo.docusign.net/restapi
DOCUSIGN_REDIRECT_URI=https://your-ngrok-url.ngrok-free.app/docusign/oauth_callback
DOCUSIGN_CLIENT_SECRET=your_client_secret
```
### Start Rails Server
```sh
rails server
```

### Expose Localhost Using Ngrok
```sh
ngrok http 3000
```
Open config/application.rb and add the following line inside the **_class Application < Rails::Application_** block:
`config.hosts << "your-ngrok-url.ngrok-free.app"`

This ensures that Rails allows incoming requests from Ngrok, enabling OAuth callbacks and webhooks to work correctly.

### Configure Ngrok Callback URL in DocuSign Developer Account
Log in to your DocuSign Developer Account
- Go to Admin Settings → Apps & Keys
- Select your integration App
- Under Redirect URIs, add:
`https://your-ngrok-url.ngrok-free.app/docusign/oauth_callback`
- Under Connect Webhook Settings, add a webhook for completion of envelop:
`https://your-ngrok-url.ngrok-free.app/docusign/webhook`
- Save changes

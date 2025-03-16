# 📜 DocuSign Rails Integration

![Ruby](https://img.shields.io/badge/Ruby-3.0%2B-red) ![Rails](https://img.shields.io/badge/Rails-7.2.2-green) ![SQLite](https://img.shields.io/badge/SQLite3-Database-blue) ![DocuSign](https://img.shields.io/badge/DocuSign-Integration-yellow)

## Overview

The **DocuSign Rails Integration** application is a Ruby on Rails app that integrates with **DocuSign** to handle document signing workflows. This app allows you to send envelopes, manage signers, and receive webhook notifications on the completion of envelope signing.

- **DocuSign API Integration**: Seamlessly integrates with the DocuSign REST API.
- **OAuth Authentication**: Uses OAuth for authenticating DocuSign account connections.
- **Webhooks**: Configured to receive notifications when documents are completed.
- **SQLite3**: Uses SQLite3 for database storage.

---

## Features

- **DocuSign Integration**: Send documents for signing and track completion statuses.
- **OAuth Flow**: Set up DocuSign OAuth authentication for secure API access.
- **Webhooks**: Receive webhook notifications when the envelope is completed.
- **Ngrok Support**: Expose your local server to the internet for testing webhooks and OAuth callbacks.

---

## Setup & Installation

To get this app up and running locally, follow the steps below:

### Prerequisites

- Ruby (version 3.0+)
- Rails (version 7.2.2+)
- SQLite3
- DocuSign Developer Account
- Ngrok (for local webhook testing)

### Steps

1. **Clone the repository**:
    ```bash
    git clone https://github.com/your-repo/docusign-rails.git
    cd docusign-rails
    ```

2. **Install dependencies**:
    ```bash
    bundle install
    ```

3. **Set up the database**:
    ```bash
    rails db:create db:migrate
    ```

4. **Set up environment variables**:
    - Create a `.env` file in the root of your project:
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

5. **Start Rails server**:
    ```bash
    rails server
    ```

6. **Expose your localhost with Ngrok**:
    ```bash
    ngrok http 3000
    ```

7. **Configure Rails to accept Ngrok requests**:
    Open `config/application.rb` and add the following line inside the `class Application < Rails::Application` block:
    ```ruby
    config.hosts << "your-ngrok-url.ngrok-free.app"
    ```

8. **Configure DocuSign settings**:
    - Log in to your **DocuSign Developer Account** and go to **Admin Settings → Apps & Keys**.
    - Select your integration app and configure the following:
      - **Redirect URI**: `https://your-ngrok-url.ngrok-free.app/docusign/oauth_callback`
      - **Webhook URL**: `https://your-ngrok-url.ngrok-free.app/docusign/webhook`

---

## Usage

- **OAuth Flow**: When you log in via DocuSign, the app will authenticate and provide an OAuth token for API requests.
- **Send Envelopes**: You can send documents for signing by making API calls to DocuSign.
- **Webhooks**: The app will handle webhook notifications to update the status of envelopes once they are signed.

---

## Technologies Used

- **Ruby on Rails**: Web framework used for building the backend.
- **DocuSign API**: Used to send and manage documents for signing.
- **Ngrok**: Exposes your localhost server to the internet for webhook testing.
- **SQLite3**: Used as the database for the application.

---

## Contributing

If you'd like to contribute to this project, please fork the repository, create a branch with your changes, and submit a pull request. Make sure to run the tests and follow the coding standards.

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## Contact

Created by **Hussnain Younas** - [FindHussnain@gmail.com](mailto:FindHussnain@gmail.com)

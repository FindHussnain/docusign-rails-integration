Rails.application.routes.draw do
  root "home#index"
  get 'docusign/oauth_callback', to: 'docusign#oauth_callback'
  get 'docusign/redirect_for_consent', to: 'docusign#redirect_for_consent'

  get 'docusign/download/:envelope_id', to: 'docusign#download_document', as: 'docusign_download'
  post 'docusign/upload', to: 'docusign#upload'
  post 'docusign/webhook', to: 'docusign_webhooks#callback'
  post 'docusign/send_document', to: 'docusign#send_document', as: :docusign_send
  get 'documents/:doc_id/status/:envelope_id', to: 'docusign#status', as: 'docusign_status'

  resources :documents
end

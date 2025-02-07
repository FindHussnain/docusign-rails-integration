class Docusign::Auth
  def self.generate_consent_url
    configuration = DocuSign_eSign::Configuration.new
    configuration.host = ENV['DOCUSIGN_BASE_URL']
    api_client = DocuSign_eSign::ApiClient.new(configuration)

    scope = 'signature impersonation'
    response_type = 'code'
    state = 'random_state_string'
    authorization_uri = api_client.get_authorization_uri(
      ENV['DOCUSIGN_CLIENT_ID'],
      scope,
      ENV['DOCUSIGN_REDIRECT_URI'],
      state,
      response_type
    )

    authorization_uri
  end

  def self.exchange_code_for_token(authorization_code)
    configuration = DocuSign_eSign::Configuration.new
    configuration.host = ENV['DOCUSIGN_BASE_URL']
    api_client = DocuSign_eSign::ApiClient.new(configuration)

    token = api_client.generate_access_token(
      ENV['DOCUSIGN_CLIENT_ID'],
      ENV['DOCUSIGN_CLIENT_SECRET'],
      authorization_code
    )

    token
  end
end

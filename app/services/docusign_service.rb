require 'rest-client'

class DocusignService
  def self.send_for_signature(file, recipient_email, session, document_model)
    retry_attempts = 1

    begin
      access_token = session[:docusign_access_token]
      raise "Access token missing!" unless access_token

      configuration = DocuSign_eSign::Configuration.new
      configuration.host = ENV['DOCUSIGN_BASE_URL']
      api_client = DocuSign_eSign::ApiClient.new(configuration)
      api_client.default_headers["Authorization"] = "Bearer #{access_token}"

      envelopes_api = DocuSign_eSign::EnvelopesApi.new(api_client)
      account_id = ENV['DOCUSIGN_ACCOUNT_ID']

      file_path = file.is_a?(Tempfile) ? file.path : file.tempfile.path
      envelope_definition = create_envelope(file_path, recipient_email)
      result = envelopes_api.create_envelope(account_id, envelope_definition)

      if result.envelope_id.present?
        puts "🔹 Envelope Created Successfully: #{result.envelope_id}"

        documents_response = envelopes_api.list_documents(account_id, result.envelope_id)
        if documents_response.envelope_documents.any?
          docusign_document_id = documents_response.envelope_documents.first.document_id

          document_model.update!(
            docusign_envelope_id: result.envelope_id,
            docusign_document_id: docusign_document_id,
            docusign_status: 'sent'
          )

          puts "🔹 Saved docusign_document_id: #{docusign_document_id}"
        else
          puts "❌ No documents returned from DocuSign for this envelope."
        end

        return result.envelope_id
      else
        puts "❌ Failed to Create Envelope"
        return nil
      end

    rescue DocuSign_eSign::ApiError => e
      if e.code == 401 && retry_attempts > 0
        puts "🔄 Token expired! Refreshing token..."
        
        if session[:docusign_refresh_token].present?
          new_token = refresh_access_token(session)
          if new_token
            session[:docusign_access_token] = new_token
            retry_attempts -= 1
            retry
          else
            puts "❌ Refresh token failed!"
            clear_session_and_redirect(session)
          end
        else
          puts "❌ No refresh token found!"
          clear_session_and_redirect(session)
        end
      else
        puts "❌ DocuSign API Error: #{e.message}"
        raise
      end
    end
  end

  def self.refresh_access_token(session)

    begin
      refresh_token = session[:docusign_refresh_token]
      raise "Refresh token missing!" unless refresh_token
  
      puts "🔄 Refreshing access token..."

      response = RestClient.post('https://account-d.docusign.com/oauth/token', {
        grant_type: 'refresh_token',
        refresh_token: refresh_token,
        client_id: ENV['DOCUSIGN_CLIENT_ID'],
        client_secret: ENV['DOCUSIGN_CLIENT_SECRET']
      })

      json_response = JSON.parse(response.body)
      new_access_token = json_response['access_token']
      session[:docusign_access_token] = new_access_token

      puts "✅ Token refreshed successfully!"
      return new_access_token
    rescue `RestClient`::Unauthorized, RestClient::BadRequest => e
      puts "❌ Refresh token expired or invalid: #{e.message}"
      session[:docusign_access_token] = nil
      session[:docusign_refresh_token] = nil
      raise "Session expired. Please sign in again."
    rescue StandardError => e
      puts "❌ Unknown error while refreshing token: #{e.message}"
      raise
    end
  end
  
  def self.clear_session_and_redirect(session)
    session.delete(:docusign_access_token)
    session.delete(:docusign_refresh_token)
    puts "🔴 Session Cleared! Redirecting to login..."
    raise "Session expired! Please sign in again."
  end

  def self.create_envelope(file_path, recipient_email)
    document_name = File.basename(file_path)

    doc = DocuSign_eSign::Document.new(
      documentBase64: Base64.encode64(File.read(file_path)),
      name: document_name,
      fileExtension: "pdf",
      documentId: "1"
    )

    signer = DocuSign_eSign::Signer.new(
      email: recipient_email,
      name: "Recipient",
      recipientId: "1",
      routingOrder: "1"
    )

    sign_here = DocuSign_eSign::SignHere.new(
      anchorString: "/signature/",
      anchorXOffset: "0",
      anchorYOffset: "0"
    )

    tabs = DocuSign_eSign::Tabs.new(signHereTabs: [sign_here])
    signer.tabs = tabs

    recipients = DocuSign_eSign::Recipients.new(signers: [signer])

    envelope_definition = DocuSign_eSign::EnvelopeDefinition.new(
      emailSubject: "Please sign this document",
      documents: [doc],
      recipients: recipients,
      status: "sent"
    )

    envelope_definition
  end

  def self.download_signed_document(envelope_id, access_token)
    configuration = DocuSign_eSign::Configuration.new
    configuration.host = ENV['DOCUSIGN_BASE_URL']
    
    api_client = DocuSign_eSign::ApiClient.new(configuration)
    api_client.default_headers["Authorization"] = "Bearer #{access_token}"
    
    envelopes_api = DocuSign_eSign::EnvelopesApi.new(api_client)
    account_id = ENV['DOCUSIGN_ACCOUNT_ID']
    
    begin
      envelope = envelopes_api.get_envelope(account_id, envelope_id)
      puts "Envelope Status: #{envelope.status}"
      return nil unless envelope.status == "completed"
      
      documents_response = envelopes_api.list_documents(account_id, envelope_id)
      puts "Documents Response: #{documents_response.inspect}"
      
      document = documents_response.envelope_documents.find { |doc| doc.document_id != "certificate" }
      unless document
        puts "❌ No valid signed documents found!"
        return nil
      end
      
      document_id = document.document_id
      puts "✅ Using Document ID: #{document_id} for download"
  
      # Download the document into a Tempfile
      tempfile = envelopes_api.get_document(account_id, document_id, envelope_id)
      
      # File path to save the document
      file_path = Rails.root.join("tmp", "signed_document_#{envelope_id}.pdf")
      FileUtils.mkdir_p(Rails.root.join("tmp"))
      
      # Copy the Tempfile content to the desired location
      FileUtils.cp(tempfile.path, file_path)
      tempfile.close # Close the tempfile after use
      tempfile.delete # Optionally delete the tempfile if not needed
      
      puts "✅ Document saved to: #{file_path}"
      file_path
    rescue DocuSign_eSign::ApiError => e
      puts "❌ Error downloading document: #{e.message}"
      puts "Response Body: #{e.response_body}" if e.response_body
      nil
    rescue StandardError => e
      puts "❌ Unexpected error: #{e.message}"
      nil
    end
  end

  def self.get_envelope_status(envelope_id, access_token)
    configuration = DocuSign_eSign::Configuration.new
    configuration.host = ENV['DOCUSIGN_BASE_URL']
    api_client = DocuSign_eSign::ApiClient.new(configuration)
    api_client.default_headers["Authorization"] = "Bearer #{access_token}"

    envelopes_api = DocuSign_eSign::EnvelopesApi.new(api_client)
    account_id = ENV['DOCUSIGN_ACCOUNT_ID']

    envelope = envelopes_api.get_envelope(account_id, envelope_id)
    envelope.status
  end
end

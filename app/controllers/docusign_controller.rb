# app/controllers/docusign_controller.rb
class DocusignController < ApplicationController
  def oauth_callback
    authorization_code = params[:code]
    token = Docusign::Auth.exchange_code_for_token(authorization_code)

    session[:docusign_access_token] = token.access_token
    session[:docusign_refresh_token] = token.refresh_token

    redirect_to documents_path, notice: 'DocuSign consent complete!'
  end
  
  def redirect_for_consent
    authorization_url = Docusign::Auth.generate_consent_url
    
    redirect_to authorization_url, allow_other_host: true
  end

  def upload
    recipient_email = params[:email]
    document_id = params[:document_id]
  
    file = if document_id.present?
             Document.find_by(id: document_id)&.file
           else
             params[:file]
           end
  
    if file.nil? || recipient_email.blank?
      redirect_to request.referer, alert: "Please provide a file and recipient email."
      return
    end

    access_token = session[:docusign_access_token]
    if access_token.nil?
      redirect_to root_path, alert: "Session expired! Please re-authenticate with DocuSign."
      return
    end
  
    file_path = prepare_file(file)

    document_model = Document.find_by(id: document_id)
  
    envelope_id = DocusignService.send_for_signature(file_path, recipient_email, session, document_model)
  
    if envelope_id.nil?
      redirect_to request.referer, alert: "Failed to send the document for signature."
      return
    end
  
    redirect_to request.referer, notice: "Document Sent Successfully!"
  end

  def status
    envelope_id = params[:envelope_id]
    access_token = session[:docusign_access_token]
    document = Document.find_by(id: params[:doc_id])

    if access_token.nil?
      flash[:alert] = "❌ Access token is missing. Please authenticate again."
      redirect_to some_error_path
      return
    end

    begin
      status = DocusignService.get_envelope_status(envelope_id, access_token)
      document.update!(docusign_status: status)
      if status == "completed"
        flash[:notice] = "✅ Document is signed and completed."
      else
        flash[:alert] = "❌ Document is not signed yet. Current status: #{status}"
      end
    rescue => e
      flash[:alert] = "❌ Failed to retrieve envelope status. Error: #{e.message}"
    end

    redirect_to request.referer
  end


  def download_document
    envelope_id = params[:envelope_id]
    access_token = session[:docusign_access_token]
    file_path = DocusignService.download_signed_document(envelope_id, access_token)
    redirect_to request.referer, notice: "Document Downloaded Successfully!"
  end

  private

  def prepare_file(file)
    if file.respond_to?(:download)
      tempfile = Tempfile.new(["document", ".pdf"])
      tempfile.binmode
      tempfile.write(file.download)
      tempfile.rewind
      tempfile
    else
      file
    end
  end

end

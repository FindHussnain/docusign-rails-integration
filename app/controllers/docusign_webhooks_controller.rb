class DocusignWebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def callback
    request_data = JSON.parse(request.body.read)
    envelope_id = request_data["data"]["envelopeId"]
    event = request_data["event"]
    document = Document&.find_by(docusign_envelope_id: envelope_id)
    
    if event == "recipient-completed"
      puts "📢 Webhook received: Envelope #{envelope_id} - Status: completed"
      document&.update!(docusign_status: "completed")
    end
    render json: { message: "Webhook received successfully" }, status: :ok
  end
end

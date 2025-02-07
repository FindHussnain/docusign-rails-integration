class HomeController < ApplicationController
  def index
    @show_documents_button = session[:docusign_access_token].present?
  end
end

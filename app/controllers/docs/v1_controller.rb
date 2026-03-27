class Docs::V1Controller < ActionController::Base
  layout false

  def show
    respond_to do |format|
      format.html
      format.yaml do
        send_file Rails.root.join("public/api/openapi.yaml"),
          type: "application/yaml; charset=utf-8",
          disposition: "inline"
      end
    end
  end
end

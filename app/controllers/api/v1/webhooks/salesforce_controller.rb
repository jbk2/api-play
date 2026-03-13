class Api::V1::Webhooks::SalesforceController < ApplicationController
  before_action :authenticate_api_key!
  def create
    webhook_event = WebhookEvent.new(
      external_event_id: salesforce_params["event_id"],
      provider: "salesforce",
      event_type: salesforce_params["type"],
      payload: JSON.parse(request.raw_post)
    )

    if webhook_event.save
      # call ProcessSalesforceWebhookJob - which runs the IngestWebhookService
      render json: { data: webhook_event, message: "webhook call received, async pricessing"  },
      status: 202
    else
      if webhook_event.errors[:external_event_id].any?
        render json: { message: "event already logged" }, status: 202
      else
        render json: { error: webhook_event.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end

  # if authd:
  # WebhookEvent.create(webhook_params)
  # checks whether WebhookEvent already exists with external_event_id
  #   if so just return 200 as ok to stop further retries:
  #
  #   if not:
  #     creates a WebhookEvent record (which starts a job that calls a service)
  #     returns a 202 (asynch)
  #   WebhookEvent record only creates i
  #   check for

  private

  def salesforce_params
    # { "event_id": "abc123", "type": "contact.updated", "data": { } }
    params.require(:webhook).permit(:event_id, :type, :data)
  end

  def authenticate_api_key!
    token = request.headers["Authorization"]&.split(" ")&.last
    @current_api_key = ApiKey.find_by(token: token)

    render json: { error: "Authorization token not recognised" },
      status: 401 unless @current_api_key
  end
end

class Api::V1::Webhooks::SalesforceController < ApplicationController
  def create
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
  end

  private

  def salesforce_params
    # { "event_id": "abc123", "type": "contact.updated", "data": { } }
    params.require(:webhook).permit(:event_id, :type, :data)
  end
end

class ApplicationController < ActionController::API
	rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
	rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity

	private

	def render_not_found(error)
		render json: { error: "not_found", message: error.message }, status: :not_found
	end

	def render_unprocessable_entity(error)
		record = error.respond_to?(:record) ? error.record : nil
		errors = record&.errors&.full_messages || [error.message]

		render json: { error: "validation_failed", messages: errors }, status: :unprocessable_entity
	end
end

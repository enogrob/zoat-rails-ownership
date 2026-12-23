class Api::V1::ProjectsController < Api::V1::BaseController
  def create
    project = current_user.projects.new(params.require(:project).permit(:name))
    if project.save
      render json: project.as_json(only: [:id, :name]), status: :created
    else
      render json: { errors: project.errors.full_messages }, status: :unprocessable_entity
    end
  end
end

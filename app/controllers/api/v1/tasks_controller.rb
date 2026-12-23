class Api::V1::TasksController < Api::V1::BaseController
  PAGE_SIZE = 50

  def index
    project = current_user.projects.find(params[:project_id])
    page = Integer(params.fetch(:page, "1"), exception: false)
    unless page && (1..10_000).cover?(page)
      return render json: { error: "invalid_page" }, status: :bad_request
    end

    tasks = project.tasks.order(created_at: :desc, id: :desc)
                   .limit(PAGE_SIZE).offset((page - 1) * PAGE_SIZE)
    render json: tasks.as_json(only: [:id, :project_id, :status])
  end

  def update
    task = Task.joins(:project).where(projects: { user_id: current_user.id }).find(params[:id])
    attributes = params.require(:task).permit(:status)
    if attributes.key?(:status) && task.update(attributes)
      render json: task.as_json(only: [:id, :project_id, :status])
    else
      render json: { error: "invalid_status" }, status: :unprocessable_entity
    end
  end
end

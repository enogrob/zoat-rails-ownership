require_relative "../test_helper"

class OwnershipTest < ActionDispatch::IntegrationTest
  setup do
    @alice = User.create!(name: "Alice")
    @bob = User.create!(name: "Bob")
    @alice_token = @alice.issue_token!
    @bob_token = @bob.issue_token!
    @project = @alice.projects.create!(name: "Alice project")
    @task = @project.tasks.create!(status: "todo")
  end

  def auth(token)
    { "Authorization" => "Bearer #{token}" }
  end

  test "creating a project assigns the authenticated owner" do
    post "/api/v1/projects", params: { project: { name: "New", user_id: @bob.id } },
         headers: auth(@alice_token), as: :json
    assert_response :created
    assert_equal @alice.id, Project.find(response.parsed_body.fetch("id")).user_id
  end

  test "owner can list tasks" do
    get "/api/v1/projects/#{@project.id}/tasks", headers: auth(@alice_token)
    assert_response :success
    assert_equal [@task.id], response.parsed_body.map { |task| task.fetch("id") }
  end

  test "another user cannot list tasks" do
    get "/api/v1/projects/#{@project.id}/tasks", headers: auth(@bob_token)
    assert_response :not_found
  end

  test "owner can update task status" do
    patch "/api/v1/tasks/#{@task.id}", params: { task: { status: "done" } },
          headers: auth(@alice_token), as: :json
    assert_response :success
    assert_equal "done", @task.reload.status
  end

  test "another user cannot update a task" do
    patch "/api/v1/tasks/#{@task.id}", params: { task: { status: "done" } },
          headers: auth(@bob_token), as: :json
    assert_response :not_found
    assert_equal "todo", @task.reload.status
  end

  test "invalid status is rejected" do
    patch "/api/v1/tasks/#{@task.id}", params: { task: { status: "unknown" } },
          headers: auth(@alice_token), as: :json
    assert_response :unprocessable_entity
    assert_equal "todo", @task.reload.status
  end

  test "missing credentials are rejected" do
    get "/api/v1/projects/#{@project.id}/tasks"
    assert_response :unauthorized
  end

  test "invalid page is rejected" do
    get "/api/v1/projects/#{@project.id}/tasks", params: { page: "0" }, headers: auth(@alice_token)
    assert_response :bad_request
  end

  test "task listing is paginated" do
    50.times { @project.tasks.create!(status: "todo") }
    get "/api/v1/projects/#{@project.id}/tasks", headers: auth(@alice_token)
    assert_response :success
    first_page = response.parsed_body.map { |task| task.fetch("id") }
    get "/api/v1/projects/#{@project.id}/tasks", params: { page: "2" }, headers: auth(@alice_token)
    assert_response :success
    second_page = response.parsed_body.map { |task| task.fetch("id") }
    assert_equal 50, first_page.size
    assert_equal 1, second_page.size
    assert_empty(first_page & second_page)
  end
end

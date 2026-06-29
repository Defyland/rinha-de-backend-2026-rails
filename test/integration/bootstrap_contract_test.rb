require "test_helper"

class BootstrapContractTest < ActionDispatch::IntegrationTest
  test "ready endpoint returns bootstrap readiness" do
    get "/ready"

    assert_response :success
    assert_equal({ "status" => "ready", "mode" => "bootstrap" }, JSON.parse(response.body))
  end

  test "fraud score endpoint is explicitly not implemented yet" do
    post "/fraud-score", as: :json

    assert_response :not_implemented
    assert_equal(
      {
        "error" => "fraud scoring is not implemented in this bootstrap",
        "mode" => "bootstrap"
      },
      JSON.parse(response.body)
    )
  end
end

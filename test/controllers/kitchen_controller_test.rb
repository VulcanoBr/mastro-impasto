require "test_helper"

class KitchenControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get kitchen_index_url
    assert_response :success
  end

  test "should get update" do
    get kitchen_update_url
    assert_response :success
  end
end

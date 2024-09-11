require 'test_helper'

class LsdDecisionactionplansControllerTest < ActionController::TestCase
  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionactionplans)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create lsd_decisionactionplans" do
    assert_difference('LsdDecisionactionplans.count') do
      post :create, :lsd_decisionactionplans => { }
    end

    assert_redirected_to lsd_decisionactionplans_path(assigns(:lsd_decisionactionplans))
  end

  test "should show lsd_decisionactionplans" do
    get :show, :id => lsd_decisionactionplans(:one).id
    assert_response :success
  end

  test "should get edit" do
    get :edit, :id => lsd_decisionactionplans(:one).id
    assert_response :success
  end

  test "should update lsd_decisionactionplans" do
    put :update, :id => lsd_decisionactionplans(:one).id, :lsd_decisionactionplans => { }
    assert_redirected_to lsd_decisionactionplans_path(assigns(:lsd_decisionactionplans))
  end

  test "should destroy lsd_decisionactionplans" do
    assert_difference('LsdDecisionactionplans.count', -1) do
      delete :destroy, :id => lsd_decisionactionplans(:one).id
    end

    assert_redirected_to lsd_decisionactionplans_path
  end
end

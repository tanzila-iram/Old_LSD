require 'test_helper'

class LsdLifeprofilehistoriesControllerTest < ActionController::TestCase
  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_lifeprofilehistories)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create lsd_lifeprofilehistory" do
    assert_difference('LsdLifeprofilehistory.count') do
      post :create, :lsd_lifeprofilehistory => { }
    end

    assert_redirected_to lsd_lifeprofilehistory_path(assigns(:lsd_lifeprofilehistory))
  end

  test "should show lsd_lifeprofilehistory" do
    get :show, :id => lsd_lifeprofilehistories(:one).id
    assert_response :success
  end

  test "should get edit" do
    get :edit, :id => lsd_lifeprofilehistories(:one).id
    assert_response :success
  end

  test "should update lsd_lifeprofilehistory" do
    put :update, :id => lsd_lifeprofilehistories(:one).id, :lsd_lifeprofilehistory => { }
    assert_redirected_to lsd_lifeprofilehistory_path(assigns(:lsd_lifeprofilehistory))
  end

  test "should destroy lsd_lifeprofilehistory" do
    assert_difference('LsdLifeprofilehistory.count', -1) do
      delete :destroy, :id => lsd_lifeprofilehistories(:one).id
    end

    assert_redirected_to lsd_lifeprofilehistories_path
  end
end

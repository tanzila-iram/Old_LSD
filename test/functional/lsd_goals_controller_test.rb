require 'test_helper'

class LsdGoalsControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_goals)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_goal
    assert_difference('LsdGoal.count') do
      post :create, :lsd_goal => { }
    end

    assert_redirected_to lsd_goal_path(assigns(:lsd_goal))
  end

  def test_should_show_lsd_goal
    get :show, :id => lsd_goals(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_goals(:one).id
    assert_response :success
  end

  def test_should_update_lsd_goal
    put :update, :id => lsd_goals(:one).id, :lsd_goal => { }
    assert_redirected_to lsd_goal_path(assigns(:lsd_goal))
  end

  def test_should_destroy_lsd_goal
    assert_difference('LsdGoal.count', -1) do
      delete :destroy, :id => lsd_goals(:one).id
    end

    assert_redirected_to lsd_goals_path
  end
end

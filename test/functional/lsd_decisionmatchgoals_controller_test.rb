require 'test_helper'

class LsdDecisionmatchgoalsControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionmatchgoals)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionmatchgoal
    assert_difference('LsdDecisionmatchgoal.count') do
      post :create, :lsd_decisionmatchgoal => { }
    end

    assert_redirected_to lsd_decisionmatchgoal_path(assigns(:lsd_decisionmatchgoal))
  end

  def test_should_show_lsd_decisionmatchgoal
    get :show, :id => lsd_decisionmatchgoals(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionmatchgoals(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionmatchgoal
    put :update, :id => lsd_decisionmatchgoals(:one).id, :lsd_decisionmatchgoal => { }
    assert_redirected_to lsd_decisionmatchgoal_path(assigns(:lsd_decisionmatchgoal))
  end

  def test_should_destroy_lsd_decisionmatchgoal
    assert_difference('LsdDecisionmatchgoal.count', -1) do
      delete :destroy, :id => lsd_decisionmatchgoals(:one).id
    end

    assert_redirected_to lsd_decisionmatchgoals_path
  end
end

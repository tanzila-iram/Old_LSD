require 'test_helper'

class LsdDecisionmatchactivitiesControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionmatchactivities)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionmatchactivity
    assert_difference('LsdDecisionmatchactivity.count') do
      post :create, :lsd_decisionmatchactivity => { }
    end

    assert_redirected_to lsd_decisionmatchactivity_path(assigns(:lsd_decisionmatchactivity))
  end

  def test_should_show_lsd_decisionmatchactivity
    get :show, :id => lsd_decisionmatchactivities(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionmatchactivities(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionmatchactivity
    put :update, :id => lsd_decisionmatchactivities(:one).id, :lsd_decisionmatchactivity => { }
    assert_redirected_to lsd_decisionmatchactivity_path(assigns(:lsd_decisionmatchactivity))
  end

  def test_should_destroy_lsd_decisionmatchactivity
    assert_difference('LsdDecisionmatchactivity.count', -1) do
      delete :destroy, :id => lsd_decisionmatchactivities(:one).id
    end

    assert_redirected_to lsd_decisionmatchactivities_path
  end
end

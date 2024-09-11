require 'test_helper'

class LsdDecisionmatchpersonalitiesControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionmatchpersonalities)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionmatchpersonality
    assert_difference('LsdDecisionmatchpersonality.count') do
      post :create, :lsd_decisionmatchpersonality => { }
    end

    assert_redirected_to lsd_decisionmatchpersonality_path(assigns(:lsd_decisionmatchpersonality))
  end

  def test_should_show_lsd_decisionmatchpersonality
    get :show, :id => lsd_decisionmatchpersonalities(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionmatchpersonalities(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionmatchpersonality
    put :update, :id => lsd_decisionmatchpersonalities(:one).id, :lsd_decisionmatchpersonality => { }
    assert_redirected_to lsd_decisionmatchpersonality_path(assigns(:lsd_decisionmatchpersonality))
  end

  def test_should_destroy_lsd_decisionmatchpersonality
    assert_difference('LsdDecisionmatchpersonality.count', -1) do
      delete :destroy, :id => lsd_decisionmatchpersonalities(:one).id
    end

    assert_redirected_to lsd_decisionmatchpersonalities_path
  end
end

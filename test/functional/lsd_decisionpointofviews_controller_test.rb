require 'test_helper'

class LsdDecisionpointofviewsControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_decisionpointofviews)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_decisionpointofview
    assert_difference('LsdDecisionpointofview.count') do
      post :create, :lsd_decisionpointofview => { }
    end

    assert_redirected_to lsd_decisionpointofview_path(assigns(:lsd_decisionpointofview))
  end

  def test_should_show_lsd_decisionpointofview
    get :show, :id => lsd_decisionpointofviews(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_decisionpointofviews(:one).id
    assert_response :success
  end

  def test_should_update_lsd_decisionpointofview
    put :update, :id => lsd_decisionpointofviews(:one).id, :lsd_decisionpointofview => { }
    assert_redirected_to lsd_decisionpointofview_path(assigns(:lsd_decisionpointofview))
  end

  def test_should_destroy_lsd_decisionpointofview
    assert_difference('LsdDecisionpointofview.count', -1) do
      delete :destroy, :id => lsd_decisionpointofviews(:one).id
    end

    assert_redirected_to lsd_decisionpointofviews_path
  end
end

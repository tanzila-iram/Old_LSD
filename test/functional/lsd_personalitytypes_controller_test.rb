require 'test_helper'

class LsdPersonalitytypesControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_personalitytypes)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_personalitytype
    assert_difference('LsdPersonalitytype.count') do
      post :create, :lsd_personalitytype => { }
    end

    assert_redirected_to lsd_personalitytype_path(assigns(:lsd_personalitytype))
  end

  def test_should_show_lsd_personalitytype
    get :show, :id => lsd_personalitytypes(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_personalitytypes(:one).id
    assert_response :success
  end

  def test_should_update_lsd_personalitytype
    put :update, :id => lsd_personalitytypes(:one).id, :lsd_personalitytype => { }
    assert_redirected_to lsd_personalitytype_path(assigns(:lsd_personalitytype))
  end

  def test_should_destroy_lsd_personalitytype
    assert_difference('LsdPersonalitytype.count', -1) do
      delete :destroy, :id => lsd_personalitytypes(:one).id
    end

    assert_redirected_to lsd_personalitytypes_path
  end
end

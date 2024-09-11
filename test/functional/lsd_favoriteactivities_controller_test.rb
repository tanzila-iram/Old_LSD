require 'test_helper'

class LsdFavoriteactivitiesControllerTest < ActionController::TestCase
  def test_should_get_index
    get :index
    assert_response :success
    assert_not_nil assigns(:lsd_favoriteactivities)
  end

  def test_should_get_new
    get :new
    assert_response :success
  end

  def test_should_create_lsd_favoriteactivity
    assert_difference('LsdFavoriteactivity.count') do
      post :create, :lsd_favoriteactivity => { }
    end

    assert_redirected_to lsd_favoriteactivity_path(assigns(:lsd_favoriteactivity))
  end

  def test_should_show_lsd_favoriteactivity
    get :show, :id => lsd_favoriteactivities(:one).id
    assert_response :success
  end

  def test_should_get_edit
    get :edit, :id => lsd_favoriteactivities(:one).id
    assert_response :success
  end

  def test_should_update_lsd_favoriteactivity
    put :update, :id => lsd_favoriteactivities(:one).id, :lsd_favoriteactivity => { }
    assert_redirected_to lsd_favoriteactivity_path(assigns(:lsd_favoriteactivity))
  end

  def test_should_destroy_lsd_favoriteactivity
    assert_difference('LsdFavoriteactivity.count', -1) do
      delete :destroy, :id => lsd_favoriteactivities(:one).id
    end

    assert_redirected_to lsd_favoriteactivities_path
  end
end

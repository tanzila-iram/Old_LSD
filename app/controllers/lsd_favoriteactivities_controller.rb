class LsdFavoriteactivitiesController < ApplicationController
  before_filter :verifyuser  

  # GET /lsd_favoriteactivities
  def index
    redirect_to "/"
  end

  # GET /lsd_favoriteactivities/1
  def show
    redirect_to "/"
  end

  # GET /lsd_favoriteactivities/new
  def new
    if(LsdFavoriteactivity.countrecords(session[:user_id]) >0 )
      redirect_to lsd_favoriteactivities_path + "/#{session[:user_id]}/edit"
    else
      @lsd_favoriteactivity = LsdFavoriteactivity.new
      @user_login = session[:user_login]
      @locale = session[:locale]
      
      @jQuery = "new_lsd_favoriteactivity"
      
      respond_to do |format|
        format.html # new.html.erb
      end
    end #end if
  end

  # GET /lsd_favoriteactivities/1/edit
  def edit
    @lsd_favoriteactivity = LsdFavoriteactivity.listAll(session[:user_id]) #find(:all, :conditions=>"lsd_users_id=#{session[:user_id]}")
    @user_login = session[:user_login]
    @locale = session[:locale]
    
    @jQuery = "edit_lsd_favoriteactivity_#{session[:user_id]}"
    
  end
  
  # GET /lsd_favoriteactivities/new/importance
  def importance
    @lsd_favoriteactivity = LsdFavoriteactivity.find_by_lsd_users_id(session[:user_id])
    @lsd_favoriteactivityData = LsdFavoriteactivity.listAll(session[:user_id])
    
    @user_login = session[:user_login]    
    @locale = session[:locale]
    @total_activities=@lsd_favoriteactivityData.size
    
    @activityList = @lsd_favoriteactivityData[0][:id].to_s
    for i in 1 .. @total_activities-1 do
        @activityList = @activityList + "|" + @lsd_favoriteactivityData[i][:id].to_s
    end 
    
    @jQuery = "edit_lsd_favoriteactivity_#{@lsd_favoriteactivity[:id]}"
    @back = edit_lsd_favoriteactivity_path(session[:user_id])
    
  end

  # POST /lsd_favoriteactivities
  def create    
    params[:lsd_favoriteactivity][:lsd_users_id] = session[:user_id] #user related id
    importance = 6
    if params[:lsd_favoriteactivity][:fa_name].strip != ""        
      params[:lsd_favoriteactivity][:fa_importance] = importance
      @lsd_favoriteactivity = LsdFavoriteactivity.new(params[:lsd_favoriteactivity])
      @lsd_favoriteactivity.save
      importance=importance-1
    end
        
    for i in 2..6 do
      if params[:"activity#{i}"].strip != ""  #nil?
        params[:lsd_favoriteactivity][:fa_name] = params[:"activity#{i}"]
        params[:lsd_favoriteactivity][:fa_importance] = importance
        @lsd_fa = LsdFavoriteactivity.new(params[:lsd_favoriteactivity])
        @lsd_fa.save
        importance=importance-1
      end
    end
    
    respond_to do |format|
     
     if(params[:comeback].to_s == "1")
       LsdUser.updateComeback("'lsd_favoriteactivities'", session[:user_id])
       format.html { redirect_to lsd_decisions_path } 
     else
       format.html { redirect_to lsd_favoriteactivities_path+"/new/importance" }
     end
    end
  end

  # PUT /lsd_favoriteactivities/1
  # PUT /lsd_favoriteactivities/1.xml
  def update
    if(params[:importance].nil?) #come from update favorite activities form
      @actual_activities = params[:activities].split "|"
      @actual_activities.delete(@actual_activities[0])
      
      importance = 6
      #update the actual activities ids
      for activity in @actual_activities do
        @lsd_favoriteactivity = LsdFavoriteactivity.find(activity)
        if(params[:"activity_#{activity}"].strip != "" )        
          @lsd_favoriteactivity.fa_name = params[:"activity_#{activity}"]
          @lsd_favoriteactivity.fa_importance = importance
          @lsd_favoriteactivity.save!
          importance=importance-1
        else
          importance = @lsd_favoriteactivity.fa_importance
          @lsd_favoriteactivity.destroy
          LsdDecision.closeDecision(session[:user_id])
        end
      end
      #create new activities
      for i in (@actual_activities.size+1)..6 do
        if(params[:"activity#{i}"].strip != "" )
          @lsd_fa = LsdFavoriteactivity.new(params[:lsd_favoriteactivity])
          @lsd_fa.lsd_users_id = session[:user_id]
          @lsd_fa.fa_name = params[:"activity#{i}"]
          @lsd_fa.fa_importance = importance
          @lsd_fa.save
          importance=importance-1
       end
      end
      
      LsdDecision.closeDecision(session[:user_id])
      
      if(params[:comeback].to_s == "1")
        LsdUser.updateComeback("'lsd_favoriteactivities'", session[:user_id])
        redirect_to lsd_decisions_path 
      else
        LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])
        redirect_to lsd_favoriteactivities_path+"/new/importance"
      end
    else #update importance
      importance = params[:importance].to_i;
      activities = params[:activities].split "|"
      for i in 1..params[:importance].to_i do
        LsdFavoriteactivity.updateimportance(activities[i-1], importance)
        importance = importance-1
      end

      if(params[:comeback].to_s == "1")
        LsdUser.updateComeback("'lsd_favoriteactivities'", session[:user_id])
        redirect_to lsd_decisions_path
      else #come back to the next step
        LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])
        if(LsdDecisionstyle.countrecords(session[:user_id]) >0 )
          redirect_to lsd_lifeprofiles_path+"/show"
        else      
          redirect_to new_lsd_decisionstyle_path
        end
      end
    end

  end

  # DELETE /lsd_favoriteactivities/1
  # DELETE /lsd_favoriteactivities/1.xml
  def destroy
    @lsd_favoriteactivity = LsdFavoriteactivity.find(params[:id])
    @lsd_favoriteactivity.destroy
    LsdDecision.closeDecision(session[:user_id])

    respond_to do |format|
      format.html { redirect_to(lsd_favoriteactivities_url) }
      format.xml  { head :ok }
    end
  end
  

  #---------------------------------------------------------------------------------------------------------------------------    
  #private
  #verify if the user session exist. If nor go to home
  #def verifyuser
  #  check = LsdUser.checkSession(session[:user_id], (t 'Emailer.simonURL'))
  #  if( check == 0)
  #    ""
  #  else
  #    flash[:checksession]=1
  #    redirect_to (check)
  #  end
  #end #end controller
  
end

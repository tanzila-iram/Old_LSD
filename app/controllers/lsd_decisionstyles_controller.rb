class LsdDecisionstylesController < ApplicationController
  before_filter :verifyuser
  
  # GET /lsd_decisionstyles
  # GET /lsd_decisionstyles.xml
  def index
    redirect_to "/"
  end

  # GET /lsd_decisionstyles/1
  # GET /lsd_decisionstyles/1.xml
  def show
    @lsd_decisionstyle = LsdDecisionstyle.find_by_lsd_users_id(session[:user_id])
    @user_login = session[:user_login]
    
    #urls for back and next navegation 
    @next_url = lsd_lifeprofiles_path + "/show"
    @back_url = lsd_decisionstyles_path + "/#{session[:user_id]}/edit"
    
    @hide_sidebar_right = 1;    
    @show=1
    
    respond_to do |format|
      format.html # show.html.erb
    end
  end

  # GET /lsd_decisionstyles/new
  # GET /lsd_decisionstyles/new.xml
  def new
    if(LsdDecisionstyle.countrecords(session[:user_id]) >0 )
      redirect_to edit_lsd_decisionstyle_path(session[:user_id])
    else
      @lsd_decisionstyle = LsdDecisionstyle.new
      @user_login = session[:user_login]
      @locale = session[:locale]
      
      @jQuery = "new_lsd_decisionstyle"
      @show=0 #for simmon bubble text
      
      respond_to do |format|
        format.html # new.html.erb
      end
    end #end if  
  end

  # GET /lsd_decisionstyles/1/edit
  def edit
    @lsd_decisionstyle = LsdDecisionstyle.find_by_lsd_users_id(session[:user_id]) 
    @user_login = session[:user_login]
    @locale = session[:locale]
    @values = @lsd_decisionstyle.ds_answers.split ":"
    
    @jQuery = "edit_lsd_decisionstyle_#{@lsd_decisionstyle.id}"
    @show=0 #for simmon bubble text
  end

  # POST /lsd_decisionstyles
  # POST /lsd_decisionstyles.xml
  def create
    params[:lsd_decisionstyle][:lsd_users_id] = session[:user_id]
    hash = Hash.new
    hash['A'] = 0
    hash['B'] = 0
    hash['I'] = 0
    hash["#{params[:lsd_decisionstyle][:ds_answers].to_s}"] = hash["#{params[:lsd_decisionstyle][:ds_answers].to_s}"]+1
    hash["#{params[:ds_answers2].to_s}"] = hash["#{params[:ds_answers2].to_s}"]+1
    hash["#{params[:ds_answers3].to_s}"] = hash["#{params[:ds_answers3].to_s}"]+1
    hash["#{params[:ds_answers4].to_s}"] = hash["#{params[:ds_answers4].to_s}"]+1
    hash["#{params[:ds_answers5].to_s}"] = hash["#{params[:ds_answers5].to_s}"]+1

    params[:lsd_decisionstyle][:ds_answers] = params[:lsd_decisionstyle][:ds_answers].to_s + ":" + params[:ds_answers2].to_s + ":" + params[:ds_answers3].to_s + ":" + params[:ds_answers4].to_s + ":" + params[:ds_answers5].to_s
    @style = hash['A'] + (hash['B'] * 3) + (hash['I'] * 5)

    if(@style <= 11 )
      params[:lsd_decisionstyle][:ds_style] = "opt_decisionstyle_analytical"
    else
      if(11 < @style && @style <= 18 )
        params[:lsd_decisionstyle][:ds_style] = "opt_decisionstyle_balanced"
      else
        params[:lsd_decisionstyle][:ds_style] = "opt_decisionstyle_intuitive"
      end    
    end
    
    
    @lsd_decisionstyle = LsdDecisionstyle.new(params[:lsd_decisionstyle])

    respond_to do |format|
      if @lsd_decisionstyle.save
        if(params[:comeback].to_s == "1")
            LsdUser.updateComeback("'lsd_decisionstyles'", session[:user_id])
            format.html { redirect_to lsd_decisions_path } 
        else
          flash[:from_edit] = "yeap" # to show animation
          format.html { redirect_to lsd_decisionstyles_path + "/show" }
        end
       else
        format.html { render :action => "new" }
       end
    end
  end

  # PUT /lsd_decisionstyles/1
  # PUT /lsd_decisionstyles/1.xml
  def update
    hash = Hash.new
    hash['A'] = 0
    hash['B'] = 0
    hash['I'] = 0
    hash["#{params[:lsd_decisionstyle][:ds_answers].to_s}"] = hash["#{params[:lsd_decisionstyle][:ds_answers].to_s}"]+1
    hash["#{params[:ds_answers2].to_s}"] = hash["#{params[:ds_answers2].to_s}"]+1
    hash["#{params[:ds_answers3].to_s}"] = hash["#{params[:ds_answers3].to_s}"]+1
    hash["#{params[:ds_answers4].to_s}"] = hash["#{params[:ds_answers4].to_s}"]+1
    hash["#{params[:ds_answers5].to_s}"] = hash["#{params[:ds_answers5].to_s}"]+1

    params[:lsd_decisionstyle][:ds_answers] = params[:lsd_decisionstyle][:ds_answers].to_s + ":" + params[:ds_answers2].to_s + ":" + params[:ds_answers3].to_s + ":" + params[:ds_answers4].to_s + ":" + params[:ds_answers5].to_s
    @style = hash['A'] + (hash['B'] * 3) + (hash['I'] * 5)

    if(@style <= 11 )
      params[:lsd_decisionstyle][:ds_style] = "opt_decisionstyle_analytical"
    else
      if(11 < @style && @style <= 18 )
        params[:lsd_decisionstyle][:ds_style] = "opt_decisionstyle_balanced"
      else
        params[:lsd_decisionstyle][:ds_style] = "opt_decisionstyle_intuitive"
      end    
    end
    @lsd_decisionstyle = LsdDecisionstyle.find(params[:id])

    respond_to do |format|
      if @lsd_decisionstyle.update_attributes(params[:lsd_decisionstyle])        
        LsdDecision.closeDecision(session[:user_id])
        if(params[:comeback].to_s == "1")
            LsdUser.updateComeback("'lsd_decisionstyles'", session[:user_id])
            format.html { redirect_to lsd_decisions_path } 
        else
          LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])
          flash[:from_edit] = "yeap" # to show animation
          format.html { redirect_to lsd_decisionstyles_path+"/show" }
        end        
      else
        format.html { render :action => "edit" }
      end
    end
  end

  # DELETE /lsd_decisionstyles/1
  # DELETE /lsd_decisionstyles/1.xml
  def destroy
    @lsd_decisionstyle = LsdDecisionstyle.find(params[:id])
    @lsd_decisionstyle.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_decisionstyles_url) }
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

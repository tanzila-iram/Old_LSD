class LsdCurrentsituationsController < ApplicationController
  before_filter :verifyuser  
  
  # GET /lsd_currentsituations
  # GET /lsd_currentsituations.xml
  def index
    redirect_to "/"
  end

  # GET /lsd_currentsituations/1
  # GET /lsd_currentsituations/1.xml
  def show
    redirect_to "/"
  end

  # GET /lsd_currentsituations/new
  # GET /lsd_currentsituations/new.xml
  def new
    if(LsdCurrentsituation.countrecords(session[:user_id]) >0 )
      redirect_to lsd_currentsituations_path + "/#{session[:user_id]}/edit"
    else
      @lsd_currentsituation = LsdCurrentsituation.new
      @user_login = session[:user_login]
      @locale = session[:locale]
      
      respond_to do |format|
        format.html # new.html.erb
        format.xml  { render :xml => @lsd_currentsituation }
      end
    end  
  end

  # GET /lsd_currentsituations/1/edit
  def edit
    @user_id = session[:user_id]
    @user_login = session[:user_login]
    @locale = session[:locale]
    
    @lsd_currentsituation = LsdCurrentsituation.getresumerecord(@user_id)     
    
  end

  # POST /lsd_currentsituations
  # POST /lsd_currentsituations.xml
  def create
    params[:lsd_currentsituation][:lsd_users_id] = session[:user_id] #user related id
    params[:lsd_currentsituation][:cs_importancelevel] = 1 
    @lsd_currentsituation = LsdCurrentsituation.new(params[:lsd_currentsituation])
    if(params[:new_from_edit].nil?)
      if params[:situation2].strip != ""
        params[:lsd_currentsituation][:cs_currentsituation] = params[:situation2]
        params[:lsd_currentsituation][:cs_importancelevel] = 2 
        @lsd_currentsituation2 = LsdCurrentsituation.new(params[:lsd_currentsituation])
      end
      if params[:situation3].strip != ""
        params[:lsd_currentsituation][:cs_currentsituation] = params[:situation3]
        params[:lsd_currentsituation][:cs_importancelevel] = 3 
        @lsd_currentsituation3 = LsdCurrentsituation.new(params[:lsd_currentsituation])
      end
    end    
    
    respond_to do |format|
      if @lsd_currentsituation.save
        if(params[:new_from_edit].nil?)
          if params[:situation2].strip != ""
            @lsd_currentsituation2.save
          end
          if params[:situation3].strip != ""
            @lsd_currentsituation3.save
          end          
          
          if(params[:comeback].to_s == "1")
            LsdUser.updateComeback("'lsd_currentsituations'", session[:user_id])
            format.html { redirect_to lsd_decisions_path } 
          else
            format.html { redirect_to new_lsd_personalitytype_path }
          end
          
        else
          format.html { redirect_to edit_lsd_currentsituation_path(session[:user_id]) }
        end #end if new from edit        
      else
        format.html { render :action => "new" }
      end
    end
  end

  # PUT /lsd_currentsituations/1
  # PUT /lsd_currentsituations/1.xml
  def update
    @actual_situations = params[:actual_situations].split "|" #_|id|id|...
    @actual_situations.delete(@actual_situations[0])
    
    #update the actual situations ids
    importance = 1
    for situation in @actual_situations do
      @lsd_situation = LsdCurrentsituation.find(situation) 
      if(params[:"lsd_currentsituation_#{situation}"].strip == "" )
          @lsd_situation.destroy
          LsdDecision.closeDecision(session[:user_id])
      else
        @lsd_situation.cs_currentsituation = params[:"lsd_currentsituation_#{situation}"]
        @lsd_situation.cs_importancelevel = importance
        @lsd_situation.save!
        importance = importance+1
      end
    end
    #create new goals
    for i in (@actual_situations.size+1)..3 do
      if(params[:"new_lsd_currentsituation_#{i}"].strip != "" )
        @lsd_cs = LsdCurrentsituation.new(params[:lsd_currentsituation])
        @lsd_cs.lsd_users_id = session[:user_id]
        @lsd_cs.cs_currentsituation = params[:"new_lsd_currentsituation_#{i}"]
        @lsd_cs.cs_importancelevel = i
        @lsd_cs.save
     end
    end
        
    LsdDecision.closeDecision(session[:user_id])
    
    if(params[:comeback].to_s == "1")
        LsdUser.updateComeback("'lsd_currentsituations'", session[:user_id])
        redirect_to lsd_decisions_path
    else        
        LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])
        redirect_to lsd_lifeprofiles_path+"/show"
    end
  end

  # DELETE /lsd_currentsituations/1
  # DELETE /lsd_currentsituations/1.xml
  def destroy
    @lsd_currentsituation = LsdCurrentsituation.find(params[:id])
    @lsd_currentsituation.destroy
    LsdDecision.closeDecision(session[:user_id])
    LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])
    respond_to do |format|
      format.html { redirect_to lsd_currentsituations_path+"/"+session[:user_id].to_s+"/edit" }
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

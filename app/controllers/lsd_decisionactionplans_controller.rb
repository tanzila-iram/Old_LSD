class LsdDecisionactionplansController < ApplicationController
  before_filter :verifyuser
  
  # GET /lsd_decisionactionplans
  # GET /lsd_decisionactionplans.xml
  def index
    redirect_to "/"
  end

  # GET /lsd_decisionactionplans/1
  # GET /lsd_decisionactionplans/1.xml
  def show
    redirect_to "/"
  end

  # GET /lsd_decisionactionplans/new
  # GET /lsd_decisionactionplans/new.xml
  def new
    @lsd_decisionactionplans = LsdDecisionactionplan.new    
    @lsd_decisionInfo = LsdDecision.getForActionPlan(session[:user_decision])    
    
    @bestalternative = @lsd_decisionInfo.d_bestoption == -1 ? "<span class=\"bold\">"+(t 'section.My_Decisions.txt_upps_tie')+"</span>" : @lsd_decisionInfo.da_name
    
    #date print format
    temp = @lsd_decisionInfo.d_creationdate.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = (t 'date.month_names')
    if(session[:locale].to_s=="en-US")
      case temp2[2].to_s
           when "01" then  dateday="st"
           when "02" then  dateday="nd"
           when "03" then  dateday="rd"
           else
              dateday="th"
        end  
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+"#{dateday} - "+temp2[0].to_s
    else
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+" - "+temp2[0].to_s
    end
    
    @user_login = session[:user_login]
    @user_public_name = session[:user_publicname]
    @decisionName = session[:user_decisionName]
    @simonBubbleSays = "actionplan"
    @locale = session[:locale]
    
    @jQuery = "new_lsd_decisionactionplan"

    respond_to do |format|
      format.html # new.html.erb
      format.xml  { render :xml => @lsd_decisionactionplans }
    end
  end

  # GET /lsd_decisionactionplans/1/edit
  def edit
    @lsd_decisionactionplans = LsdDecisionactionplan.find(:first, :conditions=>["lsd_decisions_id=#{session[:user_decision]}"])
    @lsd_decisionInfo = LsdDecision.getForActionPlan(session[:user_decision])       
    
    @bestalternative = @lsd_decisionInfo.d_bestoption == -1 ? "<span class=\"bold\">"+(t 'section.My_Decisions.txt_upps_tie')+"</span>" : @lsd_decisionInfo.da_name
    
    #date print format
    temp =  @lsd_decisionInfo.d_creationdate.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = (t 'date.month_names')
    if(session[:locale].to_s=="en-US")
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+"th - "+temp2[0].to_s
    else
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+" - "+temp2[0].to_s
    end    
    
    #marshal de-serialization
    @all_what = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_what)
    @all_when = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_when)
    @all_who = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_who)
    @all_status = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_status)
    
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @user_public_name = session[:user_publicname]
    @simonBubbleSays = "actionplan"
    @locale = session[:locale]
    @sendEmailOk = flash[:emailok].nil? ? 0 : 1
    
    @jQuery = "edit_lsd_decisionactionplan_"+@lsd_decisionactionplans.id.to_s

  end

  # POST /lsd_decisionactionplans
  # POST /lsd_decisionactionplans.xml
  def create
    params[:lsd_decisionactionplan][:lsd_decisions_id] = session[:user_decision]
    
    what_arr = Hash.new 
    when_arr = Hash.new 
    who_arr = Hash.new 
    status_arr = Hash.new 

    #0 for new form
    LsdDecisionactionplan.doHash(params,what_arr,when_arr,who_arr,status_arr,0)
    
    #marshal serialization
    params[:lsd_decisionactionplan][:ap_what]=Marshal.dump(what_arr) 
    params[:lsd_decisionactionplan][:ap_when]=Marshal.dump(when_arr) 
    params[:lsd_decisionactionplan][:ap_who]=Marshal.dump(who_arr) 
    params[:lsd_decisionactionplan][:ap_status]=Marshal.dump(status_arr) 
    
    @lsd_decisionactionplans = LsdDecisionactionplan.new(params[:lsd_decisionactionplan])
    
    respond_to do |format|      
     if @lsd_decisionactionplans.save
        LsdDecision.updateActionPlan(session[:user_decision])
          format.html { redirect_to edit_lsd_decisionactionplan_path(session[:user_decision]) }
     else
        format.html { redirect_to new_lsd_decisionactionplan_path }
     end
    end
  end

  # PUT /lsd_decisionactionplans/1
  # PUT /lsd_decisionactionplans/1.xml
  def update
    what_arr = Hash.new 
    when_arr = Hash.new 
    who_arr = Hash.new 
    status_arr = Hash.new 
    
    #1 for edit form
    LsdDecisionactionplan.doHash(params,what_arr,when_arr,who_arr,status_arr,1)
        
    @lsd_decisionactionplans = LsdDecisionactionplan.find(params[:id])
    
    #marshal serialization
    @lsd_decisionactionplans.ap_what=Marshal.dump(what_arr)
    @lsd_decisionactionplans.ap_when=Marshal.dump(when_arr)
    @lsd_decisionactionplans.ap_who=Marshal.dump(who_arr)
    @lsd_decisionactionplans.ap_status=Marshal.dump(status_arr)
    
    respond_to do |format|
      if @lsd_decisionactionplans.save!
        if(params[:comeback].to_s == "1") 
          format.html {redirect_to edit_lsd_decisionactionplan_path(session[:user_decision]) }
        else
          format.html { redirect_to lsd_decisions_path }
        end
      else
        format.html { render :action => "edit" }
        format.xml  { render :xml => @lsd_decisionactionplans.errors, :status => :unprocessable_entity }
      end
    end
  end

  # DELETE /lsd_decisionactionplans/1
  # DELETE /lsd_decisionactionplans/1.xml
  def destroy
    @lsd_decisionactionplans = LsdDecisionactionplan.find(params[:id])
    @lsd_decisionactionplans.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_decisionactionplans_url) }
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
  #
  #end #end controller
  
end

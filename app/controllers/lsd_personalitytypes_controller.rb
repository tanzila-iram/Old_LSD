class LsdPersonalitytypesController < ApplicationController
  before_filter :verifyuser
  
  # GET /lsd_personalitytypes  
  def index
    redirect_to "/"
  end
  
  # GET /lsd_personalitytypes/new/helplist
  def helplist
    @lsd_personalitytype = LsdPersonalitytype.new
    @user_login = session[:user_login]
    @locale = session[:locale]
    
    @simonBubbleSays = "personality_type_test"
    
    respond_to do |format|
      format.html # helplist.html.erb
    end
  end
  # GET /lsd_personalitytypes/new/tiebreak
  def tiebreak
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    @tie = @lsd_personalitytype.pt_tieparams
    @user_login = session[:user_login]
    @locale = session[:locale]
    
    @temp = @tie.split("&")
    
    if(@temp[0] == 'alternative')
      @define = 1 #needs to define only alternative type
      @type1 = @lsd_personalitytype.pt_dominanttype      
      @temp2 = @temp[1].split("-")  #temporal mientas el JS esta listo
      @type2 = @temp2[0]
      @options = "dominant type:"+@type1.to_s+" -- alternative tie:"+@temp[1]
    else #tie=dominant      
      @define = 2 #needs to define both alternative and dominant type
      @temp2 = @temp[1].split("-")  #temporal mientas el JS esta listo
      @type1 = @temp2[0]
      @type2 = @temp2[1]
      @options = "dominant tie:"+@temp[1]
    end 
    
    @simonBubbleSays = "personality_type_tie"
    
    respond_to do |format|
      format.html # tiebreak.html.erb
    end
  end

  # GET /lsd_personalitytypes/1
  # GET /lsd_personalitytypes/1.xml
  def show        
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    @user_login = session[:user_login]
    @locale = session[:locale]

    #urls for back and next navegation 
    if( LsdFavoriteactivity.countrecords(session[:user_id]) > 0 )
      @next_url = lsd_lifeprofiles_path+"/show"
    else 
      @next_url = new_lsd_favoriteactivity_path
    end    
    @back_url = edit_lsd_personalitytype_path(session[:user_id])

    @typedetails = {}
    @typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
    @typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
    @typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
    @typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
    @typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
    @typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]
    
    @simonBubbleSays = "personality_type_show"
    
    respond_to do |format|
      format.html # show.html.erb
    end
  end

  # GET /lsd_personalitytypes/new
  # GET /lsd_personalitytypes/new.xml
  def new
    #if the session user has already user profile information redirect to show the information
    @personality = LsdPersonalitytype.getpersonalitytype(session[:user_id])
    if(@personality != "")
#      LsdPersonalitytype.countrecords(session[:user_id]) >0
      if(@personality[0].pt_tieparams != "foo")
        redirect_to lsd_personalitytypes_path+"/new/tiebreak"
      else
        redirect_to lsd_personalitytypes_path + "/show"
      end
    else
      @lsd_personalitytype = LsdPersonalitytype.new
      @user_login = session[:user_login]
      @locale = session[:locale]
      
      @simonBubbleSays = "personality_type"
      
      respond_to do |format|
        format.html # new.html.erb
      end
    end #end if
  end

  # GET /lsd_personalitytypes/1/edit
  def edit
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    @user_login = session[:user_login]
    @locale = session[:locale]
      
    @simonBubbleSays = "personality_type"
    
  end

  # POST /lsd_personalitytypes
  # POST /lsd_personalitytypes.xml
  def create        
    params[:lsd_personalitytype][:lsd_users_id]=session[:user_id]
    if( params[:fromhelp].nil? ) #comes from initial form
       params[:lsd_personalitytype][:pt_tieparams]="foo"
       @lsd_personalitytype = LsdPersonalitytype.new(params[:lsd_personalitytype])
       respond_to do |format|
        if @lsd_personalitytype.save
          if(params[:comeback].to_s == "1")
              LsdUser.updateComeback("'lsd_personalitytypes'", session[:user_id])
              format.html { redirect_to lsd_decisions_path } 
          else
              LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])
              format.html { redirect_to lsd_personalitytypes_path+"/show" }
          end
        else
          format.html { render :action => "new" }
        end #end if @lsd_personalitytype.save
       end #end response to
    else #come from help list      
      hash = Hash.new
      hash['chk_monkey'] = params[:opt1].nil? ? 0 : params[:opt1].length
      hash['chk_squirrel'] = params[:opt2].nil? ? 0 : params[:opt2].length
      hash['chk_elephant'] = params[:opt3].nil? ? 0 : params[:opt3].length
      hash['chk_lion'] = params[:opt4].nil? ? 0 : params[:opt4].length
      hash['chk_bear'] = params[:opt5].nil? ? 0 : params[:opt5].length
      hash['chk_giraffe'] = params[:opt6].nil? ? 0 : params[:opt6].length
      
      hash2 = hash.sort {|a,b| b[1]<=>a[1]} #desc sort
            
      #select all dominant matches and then transpose (separate keys and values) and returns the keys [0]
      @dominant = hash2.select{|k,v| v >= hash2[0][1]}.transpose[0]    
      if(@dominant.length == 1)
        #remove the dominant type from hash2
        hash2.delete(hash2[0])
        #select all alternative matches and then transpose (separate keys and values) and returns the keys [0]
        @alternative = hash2.select{|k,v| v >= hash2[1][1]}.transpose[0]
        if( @alternative.length == 1 )                  
          @lsd_personalitytype = LsdPersonalitytype.find_or_create_by_lsd_users_id(session[:user_id]) 
          @lsd_personalitytype.pt_dominanttype=@dominant.to_s
          @lsd_personalitytype.pt_alternativetype=@alternative.to_s          
          @lsd_personalitytype.pt_tieparams="foo"

          respond_to do |format|
            if @lsd_personalitytype.save!
              format.html { render :action => "show" }
            else
              format.html { render :action => "new" }
            end #end if @lsd_personalitytype.save
          end #end response to
        else #tie between alternative types
          @lsd_personalitytype = LsdPersonalitytype.find_or_create_by_lsd_users_id(session[:user_id])
          @lsd_personalitytype.pt_dominanttype=@dominant.to_s
         # @lsd_personalitytype.pt_alternativetype=""
          @lsd_personalitytype.pt_tieparams="alternative&"+@alternative.join("-")

          respond_to do |format|
            if @lsd_personalitytype.save!
              format.html { redirect_to lsd_personalitytypes_path+"/new/tiebreak" }
            else
              format.html { render :action => "new" }
            end #end if save          
          end #end response to
        end # end if @alternative.length == 1
      else #tie between dominant types
        @lsd_personalitytype = LsdPersonalitytype.find_or_create_by_lsd_users_id(session[:user_id])
       # @lsd_personalitytype.pt_dominanttype=""
       # @lsd_personalitytype.pt_alternativetype=""
        @lsd_personalitytype.pt_tieparams="dominant&"+@dominant.join("-")

        respond_to do |format|
          if @lsd_personalitytype.save!
            format.html { redirect_to lsd_personalitytypes_path+"/new/tiebreak" }
          else      
            format.html { render :action => "new" }
          end #end if save
        end #end response to
      end # end if @dominant.length == 1
    end  # end if fromhelp
    
  end #end def create

  # PUT /lsd_personalitytypes/1
  # PUT /lsd_personalitytypes/1.xml
  def update
    @lsd_personalitytype = LsdPersonalitytype.find_by_lsd_users_id(session[:user_id])
    params[:lsd_personalitytype][:pt_tieparams]="foo"
    closedecisions=0
    if @lsd_personalitytype.pt_tieparams=="foo" && (@lsd_personalitytype.pt_dominanttype!=params[:lsd_personalitytype][:pt_dominanttype] || @lsd_personalitytype.pt_alternativetype!=params[:lsd_personalitytype][:pt_alternativetype])
      closedecisions=1
    end
    respond_to do |format|
      if @lsd_personalitytype.update_attributes(params[:lsd_personalitytype])
        if closedecisions == 1
          LsdDecision.closeDecision(session[:user_id])
        end
        if(params[:cometie]=="1")
          format.html { redirect_to lsd_personalitytypes_path+"/show" }
        else          
          if(params[:comeback].to_s == "1")
            LsdUser.updateComeback("'lsd_personalitytypes'", session[:user_id])
            format.html { redirect_to lsd_decisions_path } 
          else
            LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])
            format.html { redirect_to lsd_lifeprofiles_path+"/show" }
          end
        end
      else
        format.html { render :action => "edit" }
      end
    end
  end

  # DELETE /lsd_personalitytypes/1
  # DELETE /lsd_personalitytypes/1.xml
  def destroy
    @lsd_personalitytype = LsdPersonalitytype.find(session[:user_id])
    @lsd_personalitytype.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_personalitytypes_url) }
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

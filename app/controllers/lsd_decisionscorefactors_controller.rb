class LsdDecisionscorefactorsController < ApplicationController  
  before_filter :verifyuser

  #agregado jucachap
  protect_from_forgery :except => [:create, :update]
  #end.jucachap
  
  # GET /lsd_decisionscorefactors
  # GET /lsd_decisionscorefactors.xml
  def index
      redirect_to "/"
  end

  # GET /lsd_decisionscorefactors/1
  # GET /lsd_decisionscorefactors/1.xml
  def show
    redirect_to "/"
  end

  # GET /lsd_decisionscorefactors/new
  # GET /lsd_decisionscorefactors/new.xml
  def new
    @lsd_decisionalternative = LsdDecisionalternative.listAll(session[:user_decision])
    @temp_countScoreFactors = LsdDecisionscorefactor.countrecords(session[:user_decision])
    if(@temp_countScoreFactors== @lsd_decisionalternative.size) #all alternative was matched
      @lsd_decisionscorefactor = LsdDecisionscorefactor.listAll(session[:user_decision])
      redirect_to lsd_decisionscorefactors_path+"/"+@lsd_decisionscorefactor[0][:lsd_decisionalternatives_id].to_s+"/edit"
    else
      @user_login = session[:user_login]        
      @decisionName = session[:user_decisionName]
      @decisionId = session[:user_decision]
      
      @lsd_decisionscorefactor = LsdDecisionscorefactor.new
      @lsd_decisionfactor = LsdDecisionfactor.listAll(@decisionId)
      
      @count = LsdDecisionscorefactor.countrecords(@decisionId)
      @actualAlternative = @lsd_decisionalternative[@count][:id]
      @actualAlternative_name = @lsd_decisionalternative[@count][:da_name]
      
      @back_url = @count==0 ? lsd_decisionfactors_path+"/new/importance" :  edit_lsd_decisionscorefactor_path(@lsd_decisionalternative[@count-1][:id])
      
      @simonBubbleSays = "scorefactors"      
      @jQuery = "new_lsd_decisionscorefactor"
      
      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hidetools(@decisionId, @hidden_tools)    
      
      #for show the tips related to the decision
      checklistId = LsdDecision.decisionChecklistId(@decisionId)
      @checklistTips = checklistId>0 ? LsdScorefactortip.getAllCheckListTips(checklistId, session[:locale]) : nil
      
      @result_set = REXML::Document.new()

      #jucachap (edited by)
      if checklistId.to_i == 0 #cuando el id del checklist es cero se hace la busqueda solo por google con el nombre de la decision
        uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}") rescue nil
        #uri = nil
        if !uri.nil?
          @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
          begin
            # Check if @gsearch is a valid JSON object
            valid_json = JSON.parse(@gsearch)
            decoded = ActiveSupport::JSON.decode(@gsearch)
            @gsearchYAML = decoded.presence || { 'responseData' => { 'results' => [] } }
          rescue JSON::ParserError, TypeError
            # Send the empty response
            @gsearchYAML = { 'responseData' => { 'results' => [] } }
          end
        end
      else # se hace la busqueda usando los patrones establecidos en checklisttranslation (patterns)
        patron_google = LsdChecklist.google(checklistId, session[:locale])
        patron_google = @decisionName if (patron_google.to_s == "foo" || patron_google.to_s == "")
        # uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20')}") rescue nil
        # #uri = nil
        # if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
        #   @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
        #   @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
        # end
      end
      #end.jucachap
      templocale=session[:locale]
      uri = URI.parse("http://#{templocale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{@actualAlternative_name.split("(")[0].gsub(' ','_')}&format=xml") rescue nil
      #uri = nil
      if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
        templocale = session[:locale]
        xml_result_set = Net::HTTP.get_response(URI("http://#{templocale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{@actualAlternative_name.split("(")[0].gsub(' ','_').gsub('¿','')}&format=xml"))
        @result_set = REXML::Document.new(xml_result_set.body)
      end
    
      @wikititles = Array.new
      @wikidescriptions = Array.new
      @wikiurl = Array.new

      respond_to do |format|
        format.html # new.html.erb
      end
    end    
  end

  # GET /lsd_decisionscorefactors/1/edit
  def edit
    @user_login = session[:user_login]        
    @decisionName = session[:user_decisionName]  
    @decisionId = session[:user_decision]
    
    @lsd_alternatives = LsdDecisionalternative.listAll(@decisionId)
    @lsd_decisionfactor = LsdDecisionfactor.listAll(@decisionId)
    
    @actualAlternative = params[:id] 
    @actualAlternative_name = LsdDecisionalternative.find(@actualAlternative).da_name
    
    @count = 0
    
    #do an alternatives id list
    @back_url = lsd_decisionfactors_path+"/new/importance"
    @alternatives = @lsd_alternatives[0][:id].to_s
    for i in 1 .. @lsd_alternatives.size-1 do
        @alternatives = @alternatives + "|" + @lsd_alternatives[i][:id].to_s
        params[:"#{i}"] = @lsd_alternatives[i][:id].to_s + "--" + @actualAlternative.to_s
        if(@lsd_alternatives[i][:id].to_s == @actualAlternative.to_s)
          @count = i
          @back_url = edit_lsd_decisionscorefactor_path(@lsd_alternatives[i-1][:id])
        end        
    end
    
    #split factors scores
    @matchFactors_list = LsdDecisionscorefactor.getMatch(@actualAlternative, @decisionId)
    @matchFactors = @matchFactors_list.split(";") #factorid:score ; factorid:score ...    
    @factorscores = Hash.new
    for i in 0 .. @matchFactors.size-1 do
      @temp = @matchFactors[i].split(":")  #factor_id : score
      @factorscores[@temp[0]] = @temp[1]
    end
    
    #get the initial text for phrase
    case @factorscores["#{@lsd_decisionfactor[0].id}"]
      when "1" then @scoretxt = "worst"
      when "2" then @scoretxt = "poor"
      when "3" then @scoretxt = "fair"
      when "4" then @scoretxt = "great"
      when "5" then @scoretxt = "best"  
    end    

    @simonBubbleSays = "scorefactors"    
    @jQuery = "edit_lsd_decisionscorefactor_"+@actualAlternative.to_s
    
    #get selected tools
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)    
    
    #for show the tips related to the decision
    checklistId = LsdDecision.decisionChecklistId(@decisionId)
    @checklistTips = checklistId>0 ? LsdScorefactortip.getAllCheckListTips(checklistId, session[:locale]) : nil
    
    @result_set = REXML::Document.new()

    #jucachap (edited by)
    if checklistId.to_i == 0 #cuando el id del checklist es cero se hace la busqueda solo por google con el nombre de la decision
    # uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}") rescue nil
    # #uri = nil
    #   if !uri.nil?
    #     @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
    #     @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
    #   end
    else # se hace la busqueda usando los patrones establecidos en checklisttranslation (patterns)
      patron_google = LsdChecklist.google(checklistId, session[:locale])
      patron_google = @decisionName if (patron_google.to_s == "foo" || patron_google.to_s == "")
      # uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20')}") rescue nil
      # #uri = nil
      # if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
      #   @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
      #   @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
      # end
    end
    #end.jucachap
    templocale=session[:locale]
    uri = URI.parse("http://#{templocale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{@actualAlternative_name.split("(")[0].gsub(' ','_')}&format=xml") rescue nil
    #uri = nil
    if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
      templocale = session[:locale]
      xml_result_set = Net::HTTP.get_response(URI("http://#{templocale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{@actualAlternative_name.split("(")[0].gsub(' ','_').gsub('¿','')}&format=xml"))
      @result_set = REXML::Document.new(xml_result_set.body)
    end
      
    @wikititles    = Array.new
    @wikidescriptions = Array.new
    @wikiurl = Array.new
    
  end

  # POST /lsd_decisionscorefactors
  # POST /lsd_decisionscorefactors.xml
  def create
        
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET
       params[:lsd_decisionscorefactor][:lsd_decisions_id] = params[:dec_id]
       @lsd_decisionfactor = LsdDecisionfactor.listAll(params[:dec_id])
    else
       params[:lsd_decisionscorefactor][:lsd_decisions_id] = session[:user_decision]
       @lsd_decisionfactor = LsdDecisionfactor.listAll(session[:user_decision])  
    end        

    @temp = params[:"#{@lsd_decisionfactor[0][:id]}"]
    @dsf_factorscores = @lsd_decisionfactor[0].id.to_s + ":" + @temp.to_s
    @dsf_total = @lsd_decisionfactor[0].df_importance * @temp.to_i

    for i in 1 .. @lsd_decisionfactor.size-1 do
       @temp = params[:"#{@lsd_decisionfactor[i][:id]}"]
       @dsf_factorscores = @dsf_factorscores + ";" + @lsd_decisionfactor[i][:id].to_s + ":" + @temp.to_s
       @dsf_total = @dsf_total + ( @lsd_decisionfactor[i].df_importance * @temp.to_i )
    end
    params[:lsd_decisionscorefactor][:dsf_factorscores] = @dsf_factorscores
    params[:lsd_decisionscorefactor][:dsf_total] = @dsf_total
     
   #new IPHONE (jucachap)
   if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET
       #si no existe el score para una alternativa lo crea si si existe lo actualiza
       #no borra por que por integridad referencial se borran

       if LsdDecisionscorefactor.getMatch(params[:lsd_decisionscorefactor][:lsd_decisionalternatives_id], params[:lsd_decisionscorefactor][:lsd_decisions_id]) == 0
         @lsd_decisionscorefactor = LsdDecisionscorefactor.new(params[:lsd_decisionscorefactor])
         error = 1
         if @lsd_decisionscorefactor.save
           error = 0
         end  
       else #actualiza scores  
         LsdDecisionscorefactor.updateFactorsScores(@dsf_total, @dsf_factorscores, params[:lsd_decisionscorefactor][:lsd_decisionalternatives_id])
         error = 0
       end              
        respond_to do |format|          
          if error == 0
            if(LsdDecisionscorefactor.countrecords(params[:dec_id]) == LsdDecisionalternative.countrecords(params[:dec_id]))
              LsdDecision.updateComeback("'lsd_decisionscorefactors'", params[:dec_id])
            end          
            LsdDecision.updateSectionCreated([1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, nil, nil], params[:dec_id])

            format.json { render :text => "{ \"result\" : [{ \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" }], \"status\" : \"200\" }" }
          else
            format.json { render :text => "{\"result\" : [{ \"status\" : \"500\" }]}" }
          end
        end
    else
      verify_authenticity_token
    #end IPHONE (jucachap)
    #web score factors creations
      @lsd_decisionscorefactor = LsdDecisionscorefactor.new(params[:lsd_decisionscorefactor])
  
      respond_to do |format|
        if @lsd_decisionscorefactor.save                
          session[:user_decisionNavigation][5]=1
          LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])        
          if(params[:comeback].to_s == "1")
             LsdDecision.updateComeback("'lsd_decisionscorefactors'", session[:user_decision])
             format.html { redirect_to lsd_decisions_path } 
          else
              if(LsdDecisionscorefactor.countrecords(session[:user_decision]) == LsdDecisionalternative.countrecords(session[:user_decision]))
                if(session[:user_decisionNewTools][0]==1)
                  session[:user_decisionNewTools][0]=0
                  LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
                end
                #Get selected tools
                @hidden_tools = Hash.new
                LsdDecision.hidetools(session[:user_decision], @hidden_tools)
                if(@hidden_tools["hide_lifematch"]==0) #life match tool is selected
                  #goto match goals          
                  if(LsdDecisionmatchgoal.countrecords(session[:user_decision])>0)
                    @matchgoals = LsdDecisionmatchgoal.listAll(session[:user_decision])
                    format.html { redirect_to lsd_decisionmatchgoals_path+"/"+@matchgoals[0][:lsd_goals_id].to_s+"/edit"  }
                  else
                    format.html { redirect_to lsd_decisionmatchgoals_path+"/new" }
                  end
                else # life match is not a selected tool
                  if(@hidden_tools["hide_pointofview"]==0) #point of view tool is selected
                    if(LsdDecisionpointofview.countrecords(session[:user_decision])>0)
                      format.html { redirect_to edit_lsd_decisionpointofview_path(session[:user_decision]) }
                    else
                      format.html { redirect_to new_lsd_decisionpointofview_path }
                    end
                  else # redirect to process complete page
                    format.html { redirect_to lsd_decisions_path+"/show/simonsays" }
                  end #point of view is not a selected tool
                end        
              else
                format.html { redirect_to lsd_decisionscorefactors_path+"/new"  }
              end
          end #end comeback        
        else
          format.html { render :action => "new" }
        end
      end #end respond_to

    end #end if iphone

  end #end create

  # PUT /lsd_decisionscorefactors/1
  # PUT /lsd_decisionscorefactors/1.xml
  def update
    @factorsArray = Array.new
    @factorsArray = params[:factors].split("|")  #come by _|id|id|id

    #calcs the score for the alternative params[:id]
    @temp = params[:"#{@factorsArray[1]}"]
    @dsf_factorscores = @factorsArray[1].to_s + ":" + @temp.to_s
    @dsf_total = params[:"importance_#{@factorsArray[1]}"].to_i * @temp.to_i
    
    for i in 2 .. @factorsArray.size-1 do
      @temp = params[:"#{@factorsArray[i]}"]
      @dsf_factorscores = @dsf_factorscores + ";" + @factorsArray[i].to_s + ":" + @temp.to_s
      @dsf_total = @dsf_total + ( params[:"importance_#{@factorsArray[i]}"].to_i * @temp.to_i )
    end

    #new  IPHONE (jucachap)
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET
      respond_to do |format|
        if LsdDecisionscorefactor.updateFactorsScores(@dsf_total, @dsf_factorscores, params[:alt_id])

          LsdDecision.updateComeback("'lsd_decisionscorefactors'", params[:dec_id])
          
          format.json { render :text => "{ \"result\" : [ { \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" } ], \"status\" : \"200\" }" }
        else
          format.json { render :text => "{\"result\" : [ { \"status\" : \"500\" } ] }" }
        end
      end
      
    else
      verify_authenticity_token
    #end  IPHONE (jucachap)

      @alternativesArray = params[:alternatives].split("|")  #come by |id|id|id        
  
      respond_to do |format|
        if LsdDecisionscorefactor.updateFactorsScores(@dsf_total, @dsf_factorscores, params[:id])
          LsdDecision.updateComeback("'lsd_decisionscorefactors'", session[:user_decision])
          if(params[:comeback].to_s == "1")
           format.html { redirect_to lsd_decisions_path } 
          else
            @alternative_index = @alternativesArray.index(params[:id])
            if(@alternativesArray.size-1 == @alternative_index)        
  
              #The user update the score factor. thus he can navegate for all links availables - 01-28-2009
              if(session[:factorflag]==1)
                session[:factorflag]=0 #0:enable the summary
                LsdDecision.updateFactorFlag(session[:user_decision], 0)
              end
            
            if(session[:user_decisionNewTools][0]==1)
                  session[:user_decisionNewTools][0]=0
                  LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
            end
            
            #Get selected tools
              @hidden_tools = Hash.new
              LsdDecision.hidetools(session[:user_decision], @hidden_tools)
              if(@hidden_tools["hide_lifematch"]==0) #life match tool is selected
                #goto match goals          
                if(LsdDecisionmatchgoal.countrecords(session[:user_decision])>0)
                  @matchgoals = LsdDecisionmatchgoal.listAll(session[:user_decision])
                  format.html { redirect_to lsd_decisionmatchgoals_path+"/"+@matchgoals[0][:lsd_goals_id].to_s+"/edit"  }
                else
                  format.html { redirect_to lsd_decisionmatchgoals_path+"/new"  }
                end
              else # life match is not a selected tool
                if(@hidden_tools["hide_pointofview"]==0) #point of view tool is selected
                  if(LsdDecisionpointofview.countrecords(session[:user_decision])>0)
                    format.html { redirect_to edit_lsd_decisionpointofview_path(session[:user_decision]) }
                  else
                    format.html { redirect_to new_lsd_decisionpointofview_path }
                  end
                else # redirect to process complete page
                  format.html { redirect_to lsd_decisions_path+"/show/simonsays" }
                end #point of view is not a selected tool
              end  #end verify selected tools                              
            else
              #check if scorefactors has all alternatives matched 
              if(LsdDecisionscorefactor.countrecords(session[:user_decision]) < @alternativesArray.size)
                format.html { redirect_to lsd_decisionscorefactors_path+"/new"  }
              else
                format.html { redirect_to lsd_decisionscorefactors_path+"/"+@alternativesArray[@alternative_index+1].to_s+"/edit"  }
              end       
            end #end if no more alternatives
          end  #end save and come back
        else
          format.html { render :action => "edit" }
        end
      end
    end #end iphone

  end

  # DELETE /lsd_decisionscorefactors/1
  # DELETE /lsd_decisionscorefactors/1.xml
  def destroy
    @lsd_decisionscorefactor = LsdDecisionscorefactor.find(params[:id])
    @lsd_decisionscorefactor.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_decisionscorefactors_url) }
    end
  end

end #end controller

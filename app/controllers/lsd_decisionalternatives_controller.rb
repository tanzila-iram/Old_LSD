class LsdDecisionalternativesController < ApplicationController
  require 'json'

  before_filter :verifyuser

  #agregado jucachap
  protect_from_forgery :except => [:create, :update, :destroy]
  #end.jucachap

  # GET /lsd_decisionalternatives
  # GET /lsd_decisionalternatives.xml
  def index
    redirect_to "/"
  end

  # GET /lsd_decisionalternatives/1
  # GET /lsd_decisionalternatives/1.xml
  def show
    redirect_to "/"
  end

  # GET /lsd_decisionalternatives/new
  # GET /lsd_decisionalternatives/new.xml
  def new
    if( LsdDecisionalternative.countrecords(session[:user_decision]) > 0 )
      redirect_to lsd_decisionalternatives_path+"/#{session[:user_decision]}/edit"
    else      
      require 'rexml/document'
      
      @user_login = session[:user_login]
      @decisionName = session[:user_decisionName]      
      @decisionId = session[:user_decision]
      
      checklist = LsdDecision.decisionChecklistId(@decisionId)

      @help_alternatives = nil
      @locale=session[:locale]
      if(checklist>0)      
        if(LsdChecklist.has_alternative(checklist)==1)
          @help_alternatives = LsdAlternative.find(:all, :conditions=>["lsd_checklists_id=#{checklist} AND status = '1'"], :order=>"`#{@locale}` ASC")
        end
      end
      
      @lsd_decisionalternative = LsdDecisionalternative.new      
      @simonBubbleSays = "alternatives_new"

      #J query validation form id
      @jQuery = "new_lsd_decisionalternative"
      
      @hidden_tools = Hash.new
      LsdDecision.hidetools(@decisionId, @hidden_tools)
      
      @result_set = REXML::Document.new()
      
      #jucachap (edited by)
      if checklist.to_i == 0 #cuando el id del checklist es cero se hace la busqueda solo por google con el nombre de la decision
        patron_google = @decisionName
      else # se hace la busqueda usando los patrones establecidos en checklisttranslation (patterns)
        patron_google = LsdChecklist.google(checklist, session[:locale])
        patron_google = @decisionName if (patron_google.to_s == "foo" || patron_google.to_s == "")
        
        patron = LsdChecklist.wiki(checklist,session[:locale])
        if patron.to_s != "foo" && patron.to_s != ""
          xml_result_set = Net::HTTP.get_response(URI("http://#{@locale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{patron.gsub(' ','_').gsub('¿','')}&format=xml"))
          @result_set = REXML::Document.new(xml_result_set.body)
        end
      end
      uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20')}") rescue nil

      if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
         @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20')}")) #&callback=foo&context=bar
         @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
      end

      @wikititles = Array.new
      @wikidescriptions = Array.new
      @wikiurl = Array.new
 
      respond_to do |format|
        format.html # new.html.erb
      end
    end #end if alternatives exist
  end

  # GET /lsd_decisionalternatives/1/edit
  def edit
    require 'rexml/document'
    
    @lsd_decisionalternative = LsdDecisionalternative.listAll(session[:user_decision]) #for put form
    @user_login = session[:user_login] 
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @simonBubbleSays = "alternatives_edit"
    
    @jQuery = "edit_lsd_decisionalternative_#{@decisionId}"
    
    @locale=session[:locale]
    checklist = LsdDecision.decisionChecklistId(@decisionId)
    @help_alternatives = nil
    @locale=session[:locale]
    if(checklist>0)      
      if(LsdChecklist.has_alternative(checklist))
        @help_alternatives = LsdAlternative.find(:all, :conditions=>["lsd_checklists_id=#{checklist} AND status = '1'"], :order=>"`#{@locale}` ASC")
      end
    end
    
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)
    @back_url = lsd_decisions_path+"/new/tools"        
    
    @result_set = REXML::Document.new()

    #jucachap (edited by)
    if checklist.to_i == 0 #cuando el id del checklist es cero se hace la busqueda solo por google con el nombre de la decision
      patron_google = @decisionName
    else # se hace la busqueda usando los patrones establecidos en checklisttranslation (patterns)
      patron_google = LsdChecklist.google(checklist, session[:locale])
      patron_google = @decisionName if (patron_google.to_s == "foo" || patron_google.to_s == "")      

      patron = LsdChecklist.wiki(checklist,session[:locale])
      if patron.to_s != "foo" && patron.to_s != ""
        xml_result_set = Net::HTTP.get_response(URI("http://#{@locale.to_s.split("-")[0]}.wikipedia.org/w/api.php?action=opensearch&search=#{patron.gsub(' ','_').gsub('¿','')}&format=xml"))
        @result_set = REXML::Document.new(xml_result_set.body)
      end
    end
    uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20')}") rescue nil

    if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
      @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
      @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
    end
    #end.jucachap

    @wikititles = Array.new
    @wikidescriptions = Array.new
    @wikiurl = Array.new

  end #end def edit

  # POST /lsd_decisionalternatives
  # POST /lsd_decisionalternatives.xml
  def create

    #new alternatives for iPhone interface -- by jucachap
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET      
      #10-12-2009
      database_alternatives = LsdDecisionalternative.getActualDBAlternatives(params[:dec_id])
      database_alternatives_ids = database_alternatives["id"]
      database_alternatives_names = database_alternatives["name"]
      post_alternatives = Array.new #alternativas enviadas en el formulario POST dle iPhone
      #si no existe el nombre en la base de datos, se crea 10-12-2009
      db_index = database_alternatives_names.index(params[:lsd_decisionalternative][:da_name])
      params[:lsd_decisionalternative][:lsd_decisions_id] = params[:dec_id]
      if db_index.nil?        
        params[:lsd_decisionalternative][:lsd_alternatives_id] = params[:"alternative_list_1"]
        @lsd_decisionalternative = LsdDecisionalternative.new(params[:lsd_decisionalternative])
        @lsd_decisionalternative.save        
        
        temp_id_alt = @lsd_decisionalternative.returnLastAlternativeId
        LsdDecisionalternative.insertAlternativeLifeMatch(temp_id_alt, params[:dec_id])              
        @add_alter = "\"add_alternatives\" : [ { \"id\" : \"#{temp_id_alt}\", \"name\" : \"#{params[:lsd_decisionalternative][:da_name]}\" }, "
      else
        post_alternatives << params[:lsd_decisionalternative][:da_name] #alternativas enviadas en el formulario POST dle iPhone
        @add_alter = "\"add_alternatives\" : [ { \"id\" : \"#{database_alternatives_ids[db_index]}\", \"name\" : \"#{database_alternatives_names[db_index]}\" }, "
      end           
      
      for i in 2 .. 10 do
        if !params[:"alternative#{i}"].nil? && params[:"alternative#{i}"].strip != ""
          #si no existe el nombre en la base de datos, se crea 10-12-2009
          db_index = database_alternatives_names.index(params[:"alternative#{i}"])
          if db_index.nil?
            params[:lsd_decisionalternative][:da_name] = params[:"alternative#{i}"]
            params[:lsd_decisionalternative][:lsd_alternatives_id] = params[:"alternative_list_#{i}"]
            @lsd_alternative = LsdDecisionalternative.new(params[:lsd_decisionalternative])
            @lsd_alternative.save            
            LsdDecisionalternative.insertAlternativeLifeMatch(@lsd_alternative.returnLastAlternativeId, params[:dec_id])

            #crea un listado JSON con las alternativas almacenadas
            @add_alter += "{ \"id\" : \"#{@lsd_alternative.returnLastAlternativeId}\", \"name\" : \"#{params[:lsd_decisionalternative][:da_name]}\" }, "

          else #si ya existe la adiciona al resultado del json y la registra en un arreglo de alternativas ya creadas en la BD    
            post_alternatives << database_alternatives_names[db_index] #alternativas enviadas en el formulario POST dle iPhone
            #crea un listado JSON con las alternativas almacenadas
            @add_alter += "{ \"id\" : \"#{database_alternatives_ids[db_index]}\", \"name\" : \"#{database_alternatives_names[db_index]}\" }, "
          end          
        end
      end
      
      #verifica que alternativas de la BD no se han enviado en el POST para borrarlas de la BD
      for i in 0 .. database_alternatives_names.length-1 do
        if !post_alternatives.include?(database_alternatives_names[i]) #si la alternativa de la BD NO existe en las enviadas en el POST => la borra
          @lsd_alternative = LsdDecisionalternative.find(database_alternatives_ids[i])
          @lsd_alternative.destroy
          #remove the selected decision alternative
          LsdDecision.removeSelectedAlternative(params[:dec_id], database_alternatives_ids[i])
        end
      end
      
      @add_alter = @add_alter[0, @add_alter.length-2] + " ] "
      LsdDecision.update_seccion_and_comeback_off("1;1;1;0;0;0;0;0;0;0;0;0;0;0;0;;", "lsd_decisionfactors", params[:dec_id])

      respond_to do |format|
        format.json { render :text => "{ \"result\" :[{\"status\" : \"200\", \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\"}], #{@add_alter} }" }
      end
    else #navegación WEB natural
      verify_authenticity_token
    #end by jucachap

      params[:lsd_decisionalternative][:lsd_decisions_id] = session[:user_decision]
      params[:lsd_decisionalternative][:lsd_alternatives_id] = params[:"alternative_list_1"]
      @lsd_decisionalternative = LsdDecisionalternative.new(params[:lsd_decisionalternative])
      @lsd_decisionalternative.save
      LsdDecisionalternative.insertAlternativeLifeMatch(@lsd_decisionalternative.returnLastAlternativeId, session[:user_decision])

      for i in 2 .. 10 do
        if !params[:"alternative#{i}"].nil? && params[:"alternative#{i}"].strip != ""
          params[:lsd_decisionalternative][:da_name] = params[:"alternative#{i}"]
          params[:lsd_decisionalternative][:lsd_alternatives_id] = params[:"alternative_list_#{i}"]
          @lsd_alternative = LsdDecisionalternative.new(params[:lsd_decisionalternative])
          @lsd_alternative.save
          LsdDecisionalternative.insertAlternativeLifeMatch(@lsd_alternative.returnLastAlternativeId, session[:user_decision])
        end
      end
      session[:user_decisionNavigation][2]=1
      LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])

      if(params[:comeback].to_s == "1")
        LsdDecision.updateComeback("'lsd_decisionalternatives'", session[:user_decision])
        redirect_to lsd_decisions_path
      else
        @hidden_tools = Hash.new
        LsdDecision.hidetools(session[:user_decision], @hidden_tools)
        
        if(@hidden_tools["hide_scores"]==0) #factors score is a selected tool
          LsdDecision.updateComeback("'lsd_decisionfactors'", session[:user_decision])
          redirect_to lsd_decisionfactors_path+"/new" 
        else
          if(@hidden_tools["hide_lifematch"]==0) #life match tool anabled        
            if(LsdDecisionmatchgoal.countrecords(session[:user_decision])>0)
              matchgoals = LsdDecisionmatchgoal.listAll(session[:user_decision])              
              redirect_to edit_lsd_decisionmatchgoal_path(matchgoals[0][:lsd_goals_id])
            else
              LsdDecision.updateComeback("'lsd_decisionmatchgoals'", session[:user_decision])
              redirect_to new_lsd_decisionmatchgoal_path
            end
          else #life match tool disabled
            #the las option tool is points of view
            if(LsdDecisionpointofview.countrecords(session[:user_decision])>0)
              redirect_to edit_lsd_decisionpointofview_path(session[:user_decision])
            else
              LsdDecision.updateComeback("'lsd_decisionpointofviews'", session[:user_decision])
              redirect_to new_lsd_decisionpointofview_path
            end  
          end                    
        end
      end

    #new by jucachap
    end
    #end by jucachap
    
 end #end def create

  # PUT /lsd_decisionalternatives/1
  # PUT /lsd_decisionalternatives/1.xml
  def update

    #new jucachap
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone"

      @actual_alternatives = params[:actual_alternatives].split "|"
      @actual_alternatives.delete(@actual_alternatives[0])

      #update the actual alterntives ids
      for alternative in @actual_alternatives do
        @lsd_alternative = LsdDecisionalternative.find(alternative)
        if(params[:"lsd_decisionalternative_#{alternative}"].strip == "" )
          @lsd_alternative.destroy
          #remove the selected decision alternative
          LsdDecision.removeSelectedAlternative(params[:dec_id], alternative)
        else
          @lsd_alternative.da_name = params[:"lsd_decisionalternative_#{alternative}"]
          @lsd_alternative.lsd_alternatives_id = params[:"alternative_list_#{alternative}"] #id for checklist alternative
          @lsd_alternative.save!
        end
      end

      #create new alternatives
      for i in (@actual_alternatives.size+1)..10 do
        if(params[:"new_lsd_decisionalternative_#{i}"].strip != "" )
          @lsd_a = LsdDecisionalternative.new(params[:lsd_decisionalternative])
          @lsd_a.lsd_decisions_id = params[:dec_id]
          @lsd_a.da_name = params[:"new_lsd_decisionalternative_#{i}"]
          @lsd_a.lsd_alternatives_id = params[:"new_alternative_list_#{i}"] #id for checklist alternative
          @lsd_a.save
          LsdDecisionalternative.insertAlternativeLifeMatch(@lsd_a.returnLastAlternativeId, params[:dec_id])
        end
      end
       
      respond_to do |format|
        format.json { render :text => "{ \"result\" : [{ \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" }], \"status\" : \"200\" }" }
      end
      
    else

    verify_authenticity_token #PUT enviado por sistema web.
    #end jucachap
    
    @actual_alternatives = params[:actual_alternatives].split "|"
    @actual_alternatives.delete(@actual_alternatives[0])
    
     #update the actual alterntives ids
    for alternative in @actual_alternatives do
      @lsd_alternative = LsdDecisionalternative.find(alternative)
      if(params[:"lsd_decisionalternative_#{alternative}"].strip == "" )
        @lsd_alternative.destroy
        #remove the selected decision alternative 
        LsdDecision.removeSelectedAlternative(session[:user_decision],alternative)
      else        
        @lsd_alternative.da_name = params[:"lsd_decisionalternative_#{alternative}"]
        @lsd_alternative.lsd_alternatives_id = params[:"alternative_list_#{alternative}"] #id for checklist alternative
        @lsd_alternative.save!
      end      
    end
    
    #create new alternatives
    for i in (@actual_alternatives.size+1)..10 do
      if(params[:"new_lsd_decisionalternative_#{i}"].strip != "" )
        @lsd_a = LsdDecisionalternative.new(params[:lsd_decisionalternative])
        @lsd_a.lsd_decisions_id = session[:user_decision]
        @lsd_a.da_name = params[:"new_lsd_decisionalternative_#{i}"]
        @lsd_a.lsd_alternatives_id = params[:"new_alternative_list_#{i}"] #id for checklist alternative
        @lsd_a.save
        LsdDecisionalternative.insertAlternativeLifeMatch(@lsd_a.returnLastAlternativeId, session[:user_decision])
     end
   end

   if(params[:comeback].to_s == "1")
      LsdDecision.updateComeback("'lsd_decisionalternatives'", session[:user_decision])
      redirect_to lsd_decisions_path 
   else
      @hidden_tools = Hash.new
      LsdDecision.hidetools(session[:user_decision], @hidden_tools) 
      if(@hidden_tools["hide_scores"]==0) #user selects scores tool
        LsdDecision.updateComeback("'lsd_decisionfactors'", session[:user_decision]) #come back to the next step
        if(LsdDecisionfactor.countrecords(session[:user_decision])>0)          
          redirect_to lsd_decisionfactors_path+"/"+session[:user_decision].to_s+"/edit"
        else
          redirect_to lsd_decisionfactors_path+"/new"
        end
      else
        if(@hidden_tools["hide_lifematch"]==0) #life match tool anabled        
          if(LsdDecisionmatchgoal.countrecords(session[:user_decision])>0)
            matchgoals = LsdDecisionmatchgoal.listAll(session[:user_decision])              
            redirect_to edit_lsd_decisionmatchgoal_path(matchgoals[0][:lsd_goals_id])
          else
            LsdDecision.updateComeback("'lsd_decisionmatchgoals'", session[:user_decision])
            redirect_to new_lsd_decisionmatchgoal_path
          end
        else #life match tool disabled
          #the las option tool is points of view
          if(LsdDecisionpointofview.countrecords(session[:user_decision])>0)
            redirect_to edit_lsd_decisionpointofview_path(session[:user_decision])
          else
            LsdDecision.updateComeback("'lsd_decisionpointofviews'", session[:user_decision])
            redirect_to new_lsd_decisionpointofview_path
          end  
        end                    
      end      
   end #end if comeback

   #new jucachap
  end
  #end jucachap

  end

  # DELETE /lsd_decisionalternatives/1
  # DELETE /lsd_decisionalternatives/1.xml
  def destroy
    #new jucachap
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone"

      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if !params[:alt_id].nil?
        @lsd_decisionalternative = LsdDecisionalternative.find(params[:alt_id])
        @lsd_decisionalternative.destroy

        #remove the selected decision alternative
        LsdDecision.removeSelectedAlternative(params[:dec_id], params[:alt_id])

        @json_result = "{ \"result\" : [{ \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" }], \"status\" : \"200\" }"
      end

    else
      verify_authenticity_token #DELETE enviado por sistema web.
    #end jucachap

    @lsd_decisionalternative = LsdDecisionalternative.find(params[:id])
    @lsd_decisionalternative.destroy
    
    #remove the selected decision alternative 
    LsdDecision.removeSelectedAlternative(session[:user_decision],params[:id])

    #new jucachap
    end
    #end jucachap
    
    respond_to do |format|
      format.html { redirect_to lsd_decisionalternatives_path+"/"+session[:user_decision].to_s+"/edit" }
      format.json { render :text => @json_result }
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

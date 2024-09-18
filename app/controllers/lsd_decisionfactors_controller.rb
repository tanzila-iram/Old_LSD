require 'rexml/document'

class LsdDecisionfactorsController < ApplicationController
  before_filter :verifyuser

  #agregado jucachap
  protect_from_forgery :except => [:create, :update, :destroy]
  #end.jucachap
  
  # GET /lsd_decisionfactors
  # GET /lsd_decisionfactors.xml
  def index     
    redirect_to "/"
  end

  # GET /lsd_decisionfactors/1
  # GET /lsd_decisionfactors/1.xml
  def show
    redirect_to "/"
  end

  # GET /lsd_decisionfactors/new
  # GET /lsd_decisionfactors/new.xml
  def new

    if( LsdDecisionfactor.countrecords(session[:user_decision]) > 0 )
      redirect_to lsd_decisionfactors_path+"/#{session[:user_decision]}/edit"
    else    
      checklist = LsdDecision.decisionChecklistId(session[:user_decision])
      @help_factors = nil
      @locale=session[:locale]
      if(checklist>0)      
        #checklist categories
        @checklistcategories = LsdChecklist.factorcategories(checklist).strip.split ","
        #checklist factors
        @help_factors = LsdFactorlist.returnFactorList(@locale,checklist)
        @categorynamesHash = Hash.new
        @factorsIdHash = Hash.new
        @factorsNameHash = Hash.new

        #factors by categories
        LsdFactorlist.factorHelpList(@categorynamesHash, @factorsIdHash, @factorsNameHash, @checklistcategories, @help_factors, @locale)
        
        @topFactors = LsdFactorlist.get_top10factorsbydecision(checklist,@locale)
        #puts @checklistcategories.inspect
        #puts @categorynamesHash.inspect
        #puts @factorsNameHash.inspect
        #puts @factorsIdHash.inspect
      end
      
      @lsd_decisionfactor = LsdDecisionfactor.new
      @user_login = session[:user_login]
      @decisionName = session[:user_decisionName]
      @decisionId = session[:user_decision]
      
      @simonBubbleSays = "factors_new"      
      @jQuery = "new_lsd_decisionfactor"
      @importance_selected = 0
      
      #verify if life profile has data for using the life match tool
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
      # uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20')}") rescue nil
      # #uri = nil
      # if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
      #   @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
      #   @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
      # end
      #end.jucachap

      @wikititles = Array.new
      @wikidescriptions = Array.new
      @wikiurl = Array.new
           
      respond_to do |format|
        format.html # new.html.erb
      end
    end
  end
  
  # GET /lsd_decisionfactors/new/importance
  # GET /lsd_decisionfactors/new/importance.xml
  def importance

    @decisionId = session[:user_decision]
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @lsd_decisionfactor = LsdDecisionfactor.find_by_lsd_decisions_id(@decisionId) #for put form
    @lsd_decisionfactorData = LsdDecisionfactor.listAll(@decisionId)                
    
    @simonBubbleSays = "factors_importance"
    @total_factors = @lsd_decisionfactorData.size
    @jQuery = "edit_lsd_decisionfactor_"+@lsd_decisionfactor[:id].to_s
    @importance_selected = 1
    
    @js_alert = "$('##{@jQuery}').trigger('submit');"
    
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)        
        
    @factorList = @lsd_decisionfactorData[0][:id].to_s
    for i in 1 .. @total_factors-1 do
        @factorList = @factorList + "|" + @lsd_decisionfactorData[i][:id].to_s
    end

    respond_to do |format|
      format.html # importance.html.erb
    end
  end

  # GET /lsd_decisionfactors/1/edit
  def edit
    @lsd_decisionfactor = LsdDecisionfactor.listAll(session[:user_decision])
    
    checklist = LsdDecision.decisionChecklistId(session[:user_decision])
    @help_factors = nil
    @locale=session[:locale]
    if(checklist>0)      
      #checklist categories
      @checklistcategories = LsdChecklist.factorcategories(checklist).strip.split ","
      #checklist factors
      @help_factors = LsdFactorlist.returnFactorList(@locale,checklist)
      @categorynamesHash = Hash.new
      @factorsIdHash = Hash.new
      @factorsNameHash = Hash.new

      #factors by categories
      LsdFactorlist.factorHelpList(@categorynamesHash, @factorsIdHash, @factorsNameHash, @checklistcategories, @help_factors, @locale)
      @topFactors = LsdFactorlist.get_top10factorsbydecision(checklist,@locale)
    end    
    
    #@js_alert = LsdDecisionscorefactor.existrecord(session[:user_decision])>0 ? "showmessage();" : "validate_submit();"
    @js_alert = "validate_submit();"
    
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    
    @simonBubbleSays = "factors_edit"    
    @jQuery = "edit_lsd_decisionfactor_#{@decisionId}"
    @importance_selected = 0
    
    #verify if life profile has data for using the life match tool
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
    # uri = URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20')}") rescue nil
    # #uri = nil
    # if !uri.nil? #LsdDecisionscorefactor.validateURI("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{@decisionName.gsub(' ','%20')}")
    #   @gsearch = Net::HTTP.get(URI.parse("http://ajax.googleapis.com/ajax/services/search/web?v=1.0&q=#{patron_google.to_s.gsub(' ','%20').gsub('¿','')}")) #&callback=foo&context=bar
    #   @gsearchYAML = ActiveSupport::JSON.decode( @gsearch )
    # end
    #end.jucachap

    @wikititles = Array.new
    @wikidescriptions = Array.new
    @wikiurl = Array.new
      
  end

  # POST /lsd_decisionfactors
  # POST /lsd_decisionfactors.xml
  def create
    
    #new jucachap
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET

      #10-12-2009
      database_factors = LsdDecisionfactor.getActualDBFactors(params[:dec_id])
      database_factors_ids = database_factors["id"]
      database_factors_names = database_factors["name"]
      post_factors = Array.new #factores enviadas en el formulario POST del iPhone      
      #end 10-12-2009
      params[:lsd_decisionfactor][:lsd_decisions_id] = params[:dec_id]      
      totalfactors = params[:totalfactors].to_i
      importance = totalfactors
      
      #si no existe el nombre en la base de datos, se crea 10-12-2009 
      db_index = database_factors_names.index(params[:lsd_decisionfactor][:df_name])
      if db_index.nil?
        params[:lsd_decisionfactor][:df_importance] = importance
        params[:lsd_decisionfactor][:lsd_decisionfactorlist_id]  = params[:factor_list_1]
        @lsd_decisionfactor = LsdDecisionfactor.new(params[:lsd_decisionfactor])
        @lsd_decisionfactor.save
  
        #para generar el listado de actualfactors y agregarlos a la salida JSON
        temp_id_fact = @lsd_decisionfactor.returnLastFactorId
        @list_actualfactors = "\"actualfactors\" : \"#{temp_id_fact}"  
        @add_factors = "\"add_factors\" : [ { \"id\" : \"#{temp_id_fact}\", \"name\" : \"#{params[:lsd_decisionfactor][:df_name]}\", \"importance\" : \"#{importance}\"}, "
        importance = importance-1  
      else
        post_factors << params[:lsd_decisionfactor][:df_name] #alternativas enviadas en el formulario POST dle iPhone
        LsdDecisionfactor.updateimportance(database_factors_ids[db_index], importance) #si existe le actualiza la importancia

        @list_actualfactors = "\"actualfactors\" : \"#{database_factors_ids[db_index]}"  
        @add_factors = "\"add_factors\" : [ { \"id\" : \"#{database_factors_ids[db_index]}\", \"name\" : \"#{database_factors_names[db_index]}\", \"importance\" : \"#{importance}\"}, "
        
        importance = importance-1
      end
      
      for i in 2..totalfactors do
        if params[:"factor#{i}"].strip != ""
          #si no existe el nombre en la base de datos, se crea 10-12-2009 
          db_index = database_factors_names.index(params[:"factor#{i}"])
          if db_index.nil?
            params[:lsd_decisionfactor][:df_name] = params[:"factor#{i}"]
            params[:lsd_decisionfactor][:df_importance] = importance
            params[:lsd_decisionfactor][:lsd_decisionfactorlist_id]  = params[:"factor_list_#{i}"]
            @lsd_factor = LsdDecisionfactor.new(params[:lsd_decisionfactor])
            @lsd_factor.save            
  
            #crea un listado JSON con las factores almacenadas
            @add_factors += "{ \"id\" : \"#{@lsd_factor.returnLastFactorId}\", \"name\" : \"#{params[:lsd_decisionfactor][:df_name]}\", \"importance\" : \"#{importance}\"}, "
            @list_actualfactors += "|#{@lsd_factor.returnLastFactorId}"
            #end
            
            importance = importance-1
            
          else  #el factor ya existe en la base de datos, solo actualiza la importancia y organiza el json 10-12-2009 
            post_factors << database_factors_names[db_index] #alternativas enviadas en el formulario POST del iPhone
            LsdDecisionfactor.updateimportance(database_factors_ids[db_index], importance) #si existe le actualiza la importancia
            #crea un listado JSON con las factores almacenadas
            @add_factors += "{ \"id\" : \"#{database_factors_ids[db_index]}\", \"name\" : \"#{database_factors_names[db_index]}\", \"importance\" : \"#{importance}\"}, "
            @list_actualfactors += "|#{database_factors_ids[db_index]}"
            #end
            
            importance = importance-1
          end                    
        end
      end #end for
      
      #verifica que factores de la BD no se han enviado en el POST para borrarlos de la BD
      for i in 0 .. database_factors_names.length-1 do
        if !post_factors.include?(database_factors_names[i]) #si el factor de la BD NO existe en los enviados en el POST => se borra
          @lsd_factor = LsdDecisionfactor.find(database_factors_ids[i])
          @lsd_factor.destroy
        end
      end
      
      @add_factors = @add_factors[0, @add_factors.length-2] + " ] "
      @list_actualfactors += "\","
      #LsdDecision.update_seccion_and_comeback_off("1;1;1;1;1;0;0;0;0;0;0;0;0;0;0;;", "lsd_decisionscorefactors", params[:dec_id])
      LsdDecision.update_seccion_and_comeback_off("1;1;1;1;1;0;0;0;0;0;0;0;0;0;0;;", "lsd_decisionfactors", params[:dec_id])

      respond_to do |format|
        format.json { render :text => "{ \"result\" : [ { \"status\" : \"200\", \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\"}], #{@list_actualfactors} #{@add_factors} }" }
      end
      
    else
      verify_authenticity_token
    #end jucachap

    totalfactors = params[:totalfactors].to_i
    importance = totalfactors
    params[:lsd_decisionfactor][:lsd_decisions_id] = session[:user_decision]
    params[:lsd_decisionfactor][:df_importance] = importance
    params[:lsd_decisionfactor][:lsd_decisionfactorlist_id]  = params[:factor_list_1]
    @lsd_decisionfactor = LsdDecisionfactor.new(params[:lsd_decisionfactor])
    @lsd_decisionfactor.save
    
    importance = importance-1
    for i in 2..totalfactors do
      if params[:"factor#{i}"].strip != ""
        params[:lsd_decisionfactor][:df_name] = params[:"factor#{i}"]
        params[:lsd_decisionfactor][:df_importance] = importance
        params[:lsd_decisionfactor][:lsd_decisionfactorlist_id]  = params[:"factor_list_#{i}"]
        @lsd_factor = LsdDecisionfactor.new(params[:lsd_decisionfactor])
        @lsd_factor.save
        importance = importance-1
      end
    end #end for

    session[:user_decisionNavigation][3]=1
    session[:user_decisionNavigation][4]=1
    LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])    
    
    if(params[:comeback].to_s == "1")
      LsdDecision.updateComeback("'lsd_decisionfactors'", session[:user_decision])
      redirect_to lsd_decisions_path
    else #come back to the next step
      LsdDecision.updateComeback("'lsd_decisionfactors/new/importance'", session[:user_decision]) 
      redirect_to lsd_decisionfactors_path+"/new/importance"
    end

    #new jucachap
    end
    #end jucachap

  end

  # PUT /lsd_decisionfactors/1
  # PUT /lsd_decisionfactors/1.xml
  def update

    #new IPHONE(jucachap)
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone"
      if(params[:importance].nil?) #come from update factors form
        @actual_factors = params[:actual_factors].split "|"
        @actual_factors.delete(@actual_factors[0])

        #total of new factors
        totalfactors = params[:totalfactors].to_i
        importance = totalfactors
        temp=0
        #update the actual factor ids
        for factor in @actual_factors do
          @lsd_factor = LsdDecisionfactor.find(factor)
          if(params[:"lsd_decisionfactor_#{factor}"].strip == "" )
            @lsd_factor.destroy
            temp=1
          else
            @lsd_factor.df_name = params[:"lsd_decisionfactor_#{factor}"]
            @lsd_factor.lsd_decisionfactorlist_id = params[:"factor_list_#{factor}"]
            @lsd_factor.df_importance = importance
            @lsd_factor.save!
            importance = importance-1
          end
        end
        #create new factor
        for i in (@actual_factors.size+1)..15 do
          if(params[:"new_lsd_decisionfactor_#{i}"].strip != "" )
            @lsd_f = LsdDecisionfactor.new(params[:lsd_decisionfactor])
            @lsd_f.lsd_decisions_id = params[:dec_id]
            @lsd_f.df_name = params[:"new_lsd_decisionfactor_#{i}"]
            @lsd_f.df_importance = importance
            @lsd_f.lsd_decisionfactorlist_id = params[:"new_factor_list_#{i}"]
            @lsd_f.save
            importance = importance-1
         end
        end

        LsdDecision.update_seccion_and_comeback_off("1;1;1;1;1;0;0;0;0;0;0;0;0;0;0;;", "lsd_decisionfactors/new/importance", params[:dec_id])
        respond_to do |format|
          format.json { render :text => "{ \"result\" : [{ \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" }], \"status\" : \"200\" }" }
        end
      else #came from factor importance level page
        importance = params[:importance].to_i;
        if( params[:factors] != params[:actualfactors]) #no changes
          factors = params[:factors].split "|"
          for i in 1..params[:importance].to_i do
            LsdDecisionfactor.updateimportance(factors[i-1], importance)
            importance = importance-1
          end
        end
        LsdDecision.update_seccion_and_comeback_off("1;1;1;1;1;0;0;0;0;0;0;0;0;0;0;;", "lsd_decisionfactors/new/importance", params[:dec_id])
        respond_to do |format|
          format.json { render :text => "{ \"result\" : [{ \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" }], \"status\" : \"200\" }" }
        end
      end
    else #end IPHONE(jucachap)
      verify_authenticity_token #PUT enviado por sistema web.
      if(params[:importance].nil?) #come from update factors form
        @actual_factors = params[:actual_factors].split "|"
        @actual_factors.delete(@actual_factors[0])
        
        #total of new factors
        totalfactors = params[:totalfactors].to_i
        importance = totalfactors
        temp=0
        #update the actual factor ids
        for factor in @actual_factors do
          @lsd_factor = LsdDecisionfactor.find(factor)
          if(params[:"lsd_decisionfactor_#{factor}"].strip == "" )      
            @lsd_factor.destroy
            temp=1          
          else          
            @lsd_factor.df_name = params[:"lsd_decisionfactor_#{factor}"]
            @lsd_factor.lsd_decisionfactorlist_id = params[:"factor_list_#{factor}"]
            @lsd_factor.df_importance = importance
            @lsd_factor.save!
            importance = importance-1
          end
        end      
        
        #create new factor
        for i in (@actual_factors.size+1)..15 do
          if(params[:"new_lsd_decisionfactor_#{i}"].strip != "" )
            @lsd_f = LsdDecisionfactor.new(params[:lsd_decisionfactor])
            @lsd_f.lsd_decisions_id = session[:user_decision]
            @lsd_f.df_name = params[:"new_lsd_decisionfactor_#{i}"]
            @lsd_f.df_importance = importance
            @lsd_f.lsd_decisionfactorlist_id = params[:"new_factor_list_#{i}"]
            @lsd_f.save
            importance = importance-1
         end
       end
    
       #if a factor is removed the factor's score are reseted
        if(temp==1 && session[:user_decisionNavigation][5]==1)
          #LsdDecisionscorefactor.resetFactorsScores(session[:user_decision])
          LsdDecision.updateFactorFlag(session[:user_decision],1)
          session[:factorflag]=1 #1: summary disable
          flash[:reviewscorefactors]=1  #alert for user to reviewing the score factors
        end
        
       if(params[:comeback].to_s == "1")
          LsdDecision.updateComeback("'lsd_decisionfactors'", session[:user_decision])
          redirect_to lsd_decisions_path
       else #come back to the next step
         LsdDecision.updateComeback("'lsd_decisionfactors/new/importance'", session[:user_decision]) 
         redirect_to lsd_decisionfactors_path+"/new/importance"
       end    
      else #came from factor importance level page      
        importance = params[:importance].to_i;
        if( params[:factors] != params[:actualfactors]) #no changes      
          factors = params[:factors].split "|"
          for i in 1..params[:importance].to_i do
            LsdDecisionfactor.updateimportance(factors[i-1], importance)
            importance = importance-1
          end
          if( session[:user_decisionNavigation][5]==1 )#factor scores already in use
            #LsdDecisionscorefactor.resetFactorsScores(session[:user_decision])
            LsdDecision.updateFactorFlag(session[:user_decision],1)
            session[:factorflag]=1 #1: summary disable
            flash[:reviewscorefactors]=1 #alert for user to reviewing the score factors
          end      
        end
  
        LsdDecision.updateComeback("'lsd_decisionfactors/new/importance'", session[:user_decision]) 
        if(params[:comeback].to_s == "1")        
          redirect_to lsd_decisions_path
        else #come back to the next step       
          if(LsdDecisionscorefactor.countrecords(session[:user_decision])>0)
            @lsd_decisionscorefactor = LsdDecisionscorefactor.listAll(session[:user_decision])
            redirect_to edit_lsd_decisionscorefactor_path(@lsd_decisionscorefactor[0][:lsd_decisionalternatives_id])
          else
            redirect_to new_lsd_decisionscorefactor_path
          end
        end
      end #end importance.nil?
    end #end IPHONE

  end

  # DELETE /lsd_decisionfactors/1
  # DELETE /lsd_decisionfactors/1.xml
  def destroy

    #new jucachap
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone"

      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if !params[:fact_id].nil?
        @lsd_decisionfactor = LsdDecisionfactor.find(params[:fact_id])
        importancedeleted = @lsd_decisionfactor.df_importance
        @lsd_decisionfactor.destroy

        #update the importance values for all decision factors
        LsdDecisionfactor.updateimportancevalues(params[:dec_id], importancedeleted)

        #if a factor is removed the factor's score are reseted
        LsdDecision.updateFactorFlag(params[:dec_id], 1)
        
        @json_result = "{ \"result\" : [{ \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" }], \"status\" : \"200\" }"
      end

    else
      verify_authenticity_token #DELETE enviado por sistema web.
    #end jucachap

    @lsd_decisionfactor = LsdDecisionfactor.find(params[:id])
    importancedeleted = @lsd_decisionfactor.df_importance
    @lsd_decisionfactor.destroy
    
    #update the importance values for all decision factors
    LsdDecisionfactor.updateimportancevalues(session[:user_decision],importancedeleted)

    #if a factor is removed the factor's score are reseted
    #LsdDecisionscorefactor.resetFactorsScores(session[:user_decision])
    LsdDecision.updateFactorFlag(session[:user_decision],1)

    #new jucachap
    end
    #end jucachap

    respond_to do |format|
      format.html { redirect_to lsd_decisionfactors_path+"/"+session[:user_decision]+"/edit" }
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

class PagesController < ApplicationController

    protect_from_forgery :only => [:reportabuse, :contactusemail]

    #GET request
    def index        
      @images_lang = I18n.locale            
      @simonmessage=LsdSimonmessage.getHomeMessage(I18n.locale)
      #@page_title="Let Simon Decide helps you make smart decisions."
      @homepage=1
      
      #retrieve last decisions information
      @publicdecisions = LsdDecision.publicDecisions_homepage(@images_lang)
      @totalbypublicdecisions = Array.new(@publicdecisions.length)
      @totallikesbypublicdecision = Array.new(@publicdecisions.length)
      @totalcommentsbypublicdecision = Array.new(@publicdecisions.length)
      i = 0
      for publicdecision in @publicdecisions do
        @totalbypublicdecisions[i] = LsdDecision.countbydecision(@publicdecisions[i].d_name)
        @totallikesbypublicdecision[i] = LsdDecisionlike.find(:all, :select => "count(dl_like) AS `total`", :conditions => ["lsd_decisions_id = ?", @publicdecisions[i].id])
        @totalcommentsbypublicdecision[i] = LsdDecisioncomment.find(:all, :select => "count(id) AS `total`", :conditions => ["lsd_decisions_id = ? and state = 'active'", publicdecision.id])
        i += 1
      end

      #de esta manera obtenemos las posiciones no repetidas para sacar el listado del home
      #smart simonities decisions
      @publicdecisions_random2 = Array.new(15) { 0 }
      @publicdecisions_random = Array.new(5)
      i = 0
      while i < 5
        randval = rand(15)
        if @publicdecisions_random2[randval] == 0
          @publicdecisions_random2[randval] = 1
          i += 1
        end
      end

      i = 0
      j = 0
      for pubdec in @publicdecisions_random2 do
        if pubdec == 1
          @publicdecisions_random[j] = i
          j += 1
        end
        i += 1
      end

      #for public decision url path
      all_check_list = LsdChecklist.listAll(I18n.locale)
      @check_names = Array.new()
      for check_list in all_check_list do
        @check_names[check_list.id] = check_list.locale.strip.gsub(/\s/, "-").gsub(/[^\w-]/, '').downcase
      end
      
      #edited by jucachap
      #retrieve new checklists
      @checklists = LsdDecision.mostselectedchecklists(@images_lang)
      #end edited

      #retrieve home testimonial
      @testimonial = LsdTestimonial.hometestimonial(@images_lang)
      #retrieve press
      @press = LsdPress.homepress

      #get total of decisions made until to date
      @total_decisions = "#{LsdDecision.total_decisions_homepage.total}"
      @total_decisions = "#{@total_decisions[0, @total_decisions.size-3]},#{@total_decisions[@total_decisions.size-3, @total_decisions.size]}" if @total_decisions.size > 3
      
      #code for connect facebook app with simon
      @facebook_app = 1 if !params[:facebook_app].nil? && params[:facebook_app]=="facebook"

      #jucachap, february 2 / 2010
      @meta_description = "Let Simon Decide is a decision making site that gives advice to help you decide what option you should choose."
    end
    
    #GET request
    def helpothers
      decisionsLocale = (!params[:lang].nil? && params[:lang].strip!="" && (LOCALES_AVAILABLE.include?("#{params[:lang]}"))) ? params[:lang] : I18n.locale
      # step 1: set the variables you'll need
      page = (params[:page] ||= 1).to_i
      items_per_page = 20
      offset = (page - 1) * items_per_page

      @var_sdt = params[:sdt]    
      @var_sdt = params[:sdt]   
      @decisiontypesearch = !params[:sdt].nil? && params[:sdt].strip!="" ? params[:sdt] : ""

      #Agregado jucachap
      #:pdid --> para recuperar a que decision le habia hecho click antes de loguearse
      @tmp_id_decision = !params[:pdid].nil? && params[:pdid].strip!="" ? params[:pdid] : ""
      if @tmp_id_decision != ""
        @tmp_name = LsdDecision.find(@tmp_id_decision, :select => 'id, d_name').d_name
        @lsd_publicdecisions = LsdDecision.publicDecisions(decisionsLocale, "", @tmp_name.to_s)
      else
        @lsd_publicdecisions = LsdDecision.publicDecisions(decisionsLocale, @decisiontypesearch, "")
      end
      #fin.Agregado
        
      @decisionTypes = LsdDecision.decisionDecitionTypes(decisionsLocale)
      
      # step 3: create a Paginator, the second argument has to be the number of ALL items on all pages
      @item_pages = Paginator.new(self, @lsd_publicdecisions.length, items_per_page, page)

      # step 4: only make a subset of @items available to the view
      @lsd_publicdecisions = @lsd_publicdecisions[offset..(offset + items_per_page - 1)]

      #add.jucachap {numero de Likes y Comments por decision publica}
      @totallikesbypublicdecision = Array.new(@lsd_publicdecisions.size)
      @totalcommentsbypublicdecision = Array.new(@lsd_publicdecisions.size)
      i = 0
      for publicdecision in @lsd_publicdecisions do
        @totallikesbypublicdecision[i] = LsdDecisionlike.find(:all, :select => "count(dl_like) AS `total`", :conditions => ["lsd_decisions_id = ?", publicdecision.id])
        @totalcommentsbypublicdecision[i] = LsdDecisioncomment.find(:all, :select => "count(id) AS `total`", :conditions => ["lsd_decisions_id = ? and state = 'active'", publicdecision.id])
        i += 1
      end
      #end.add.jucachap
      
      @other_locales = LOCALES_AVAILABLE.clone()
      @other_locales.delete("#{decisionsLocale}")
      
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_helpothers'}</a>"        
      @images_lang = I18n.locale
      
      @abuseemailOk = (!flash[:emailok].nil?)? 1 : 0
      flash[:emailok]=nil
      
      @page_title="Decisions from Simon's Online Community"
      
      all_check_list = LsdChecklist.listAll(I18n.locale)
      @check_names = Array.new()
      for check_list in all_check_list do
        @check_names[check_list.id] = check_list.locale.strip.gsub(/\s/, "-").gsub(/[^\w-]/, '').downcase
      end

      #get totals of decisions, alternatives and factors taken until to date
      @total_decisions = "#{LsdDecision.total_decisions_homepage.total}"
      @total_decisions = "#{@total_decisions[0, @total_decisions.size-3]},#{@total_decisions[@total_decisions.size-3, @total_decisions.size]}" if @total_decisions.size > 3
      #number times factors used
      @total_factors = "#{LsdFactorlist.get_total_factors_used.total}"
      @total_factors = "#{@total_factors[0, @total_factors.size-3]},#{@total_factors[@total_factors.size-3, @total_factors.size]}" if @total_factors.size > 3
      #number times alternatives was used
      @total_alternatives = "#{LsdDecisionalternative.get_total_alternatives_used.total}"
      @total_alternatives = "#{@total_alternatives[0, @total_alternatives.size-3]},#{@total_alternatives[@total_alternatives.size-3, @total_alternatives.size]}" if @total_alternatives.size > 3
      #end totals
      
      @page_title = "Get advice from seeing how Simon's users decide."
      @meta_description = "For advice and help deciding what you should choose, look at how  other users have decided."
    end
  
    #GET request
    def checklists
      @lsd_checklists = LsdChecklist.listAll(I18n.locale)
      #new.jucachap
      for pub_decision in @lsd_checklists do
        pub_decision[:count] = LsdDecision.countbydecision_checklist(LsdDecision.get_checklisttranslation_by_id(pub_decision[:id]))#(pub_decision[:locale])
        pub_decision[:count] = (pub_decision[:count][0].nil? ? 0 : pub_decision[:count][0].total.to_i) + (pub_decision[:count][1].nil? ? 0 : pub_decision[:count][1].total.to_i)
        #pub_decision[:pdid] = LsdDecision.find(:first, :conditions => "d_name LIKE '#{pub_decision[:locale]}'")
        pub_decision[:pdid] = LsdDecision.find(:first, :conditions => "lsd_checklist_id = '#{pub_decision[:id]}'")
      end

      #get totals of decisions, alternatives and factors taken until to date
      @total_decisions = "#{LsdDecision.total_decisions_homepage.total}"
      @total_decisions = "#{@total_decisions[0, @total_decisions.size-3]},#{@total_decisions[@total_decisions.size-3, @total_decisions.size]}" if @total_decisions.size > 3
      #number times factors used
      @total_factors = "#{LsdFactorlist.get_total_factors_used.total}"
      @total_factors = "#{@total_factors[0, @total_factors.size-3]},#{@total_factors[@total_factors.size-3, @total_factors.size]}" if @total_factors.size > 3
      #number times alternatives was used
      @total_alternatives = "#{LsdDecisionalternative.get_total_alternatives_used.total}"
      @total_alternatives = "#{@total_alternatives[0, @total_alternatives.size-3]},#{@total_alternatives[@total_alternatives.size-3, @total_alternatives.size]}" if @total_alternatives.size > 3
      #end totals

      #end.new
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_checklists'}</a>" 
      @useremail = session[:user_login]
      @images_lang = I18n.locale
      @suggestOk = (!flash[:emailok].nil?)? 1 : 0
      @page_title = "Expert decision checklists and advice you should consider when trying to decide."
      @meta_description = "Get advice from lists of important factors and alternatives you should review in order to decide on your best option."
      flash[:emailok]=nil
    end
    
    #GET request
    def resources
      @lsd_resources = LsdResource.listAllResourcesByChecklist(I18n.locale)       
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_resources'}</a>"        
      @images_lang = I18n.locale
      @page_title = "College Career Money Decision Resources"

      #new jucachap
      @funresources = LsdResource.listAllFunResources
      @page_title = "Websites and guides to give advice and help you decide."
      @meta_description = "List of useful resources for advice and tips that will help you decide what you should do."
      #end jucachap
    end
  
    #GET request
    def simonspoll
      @lsd_simonpolls = LsdSimonpoll.listAll(I18n.locale)   
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_polls'}</a>"        
      @images_lang = I18n.locale
      @page_title = "Help Make Smart Community Decisions"
      @simonpolls = 1

      commentsLocale = (!params[:lang].nil? && params[:lang].strip!="" && (LOCALES_AVAILABLE.include?("#{params[:lang]}"))) ? params[:lang] : I18n.locale
      @other_locales = LOCALES_AVAILABLE.clone()
      @other_locales.delete("#{commentsLocale}")

      @lsd_simoncomments = LsdSimoncomment.find(:all, :conditions => ["locale = ?", commentsLocale], :order => "sc_creationdate DESC")
      @comments = !@lsd_simoncomments.empty?

      @page_title = "Give advice to help others decide and get advice on your decisions."
      @meta_description = "Decide to share your opinions, ask for help, and give Simon advice for how he should improve his decision tools."
    end
  
    #GET request
    def othersimonities
      #@lsd_testimonials = LsdTestimonial.listAll(I18n.locale)
      @lsd_testimonials = LsdTestimonial.find(:all)
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_othersimonities'}</a>"        
      @images_lang = I18n.locale
      @page_title = "User Reviews of Decision Making Tools"
    end
    
    #GET request
    def about
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_about'}</a>"
      @images_lang = I18n.locale

      @page_title = "Team of experts who decide to give decision help, tips, and advice."
      @meta_description = "Decision making experts who give advice to help you figure out how you should decide."
    end
    
    #GET request
    def contactus 
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_contactus'}</a>"        
      @images_lang = I18n.locale
      @contactOk = (!flash[:emailok].nil?)? 1 : 0

      @page_title = "How should you contact the decision making team with questions and advice?"
      @meta_description = "Here is how to contact Simon with questions and advice should you decide you have something to say."

      flash[:emailok]=nil      
    end

    #GET request
    def privacy
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_privacy'}</a>"        
      @images_lang = I18n.locale
      @hide_templateHeader = (!params[:reg].nil? && params[:reg]=="1")? 1 : 0

      @page_title = "Let Simon Decide respects the privacy of your account information and how you decide."
      @meta_description = "Users should feel confident that Let Simon Decide chooses to protect the privacy of community members and their decisions."
    end
    
    #GET request
    def promise
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_promise'}</a>"        
      @images_lang = I18n.locale
      @page_title = "Decision making advice to help you decide"
      @meta_description = "Why you should use Let Simon Decide for advice to make the right decision."
    end
    
    #GET request
    def simonrules
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_rules'}</a>"
      @images_lang = I18n.locale

      @page_title = "Decision making rules you should follow on Let Simon Decide."
      @meta_description = "Rules users should follow if they decide to use decision making tools and advice."
    end
    
    #GET request
    def terms
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_terms'}</a>"        
      @images_lang = I18n.locale
      @hide_templateHeader = (!params[:reg].nil? && params[:reg]=="1")? 1 : 0

      @page_title = "Terms of use for users who decide to use Let Simon Decide decision tools and advice."
      @meta_description = "Users should understand these terms of use when using Let Simon Decide to get advice and make decide on an alternative."
    end
  
    def calculatesresult
      @hide_templateHeader=1
      @page_title = ""
    end
  
    def features      
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_features'}</a>"
      @images_lang = I18n.locale
      @page_title = "Decision process gives help and advice that makes it easy to decide."
      @meta_description = "Decision tool features that give advice and help you figure out how you should decide."
    end
  
    def press
      @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.page_press'}</a>"
      @images_lang = I18n.locale
      @lsd_press = LsdPress.listAll
      @page_title = ""
    end
#-------------------------------------------------------------
#sending emails from users to support@letsimondecide.com
#-------------------------------------------------------------
  def suggestdecision
      LsdEmailer.deliver_suggestdecision(params[:decisionname], params[:decisionobjective], params[:useremail], params[:flag], "Sugerencia de decision para SIMON", session[:locale])
      flash[:emailok] = 1
      redirect_to "/pages/checklists"
  end
    
  def contactusemail
      LsdEmailer.deliver_contactus(params[:name], params[:email], params[:subject], params[:message], (t 'pages.ContactUs.txt_email_subject'), session[:locale])
      flash[:emailok] = 1
      redirect_to "/pages/contactus"
  end
  
  def reportabuse
      user = session[:user_login].nil? ? "anonymous" : session[:user_login]
      subject = "Report Abuse - Let Simon Decide"
      LsdEmailer.deliver_reportabuse(user, subject, params[:message])
      flash[:emailok] = 1
      redirect_to "/pages/helpothers"
  end

  #-------------------------------------------------------------
  #Web services [JSON, formato text.]
  #-------------------------------------------------------------

  # Entrega las categorias de los checklists, formato json.
  # requiere parametros por GET.
  # => :locale  [en-US, es-MX]
  # => :disp    [iphone]
  # => :sid     [codigo de sesion entregado en el login por webservice]
  def getdecisioncategories

    if verifyuser
      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      params[:sid] = (params[:sid].strip == "" ? nil : params[:sid].strip) #falta validar q este codigo exista con algun usuario y pertenezca a una sesion iphone

      if !params[:locale].nil? && (params[:locale] == "en-US" || params[:locale] == "es-MX") && !params[:disp].nil? && params[:disp] == "iphone" && !params[:sid].nil?

        @lsd_checklist = LsdChecklist.listAll(params[:locale])
        category_label = "FOO"
        json_categories = ""
        #json_decisiontypes = Array.new(@lsd_checklist.length)

        for checklist in @lsd_checklist do
          if category_label != checklist.category_key
            json_categories += "{ \"id\" :  \"#{checklist.category_key}\", \"name\" : \"" + t("pages.Checklists.txt_category_#{checklist.category_key}") + "\"}, "
          end
          category_label = checklist.category_key
        end

        @json_result = "{\"result\" : [#{json_categories[0, json_categories.length-2]}], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\"}"
      end

      #create in the view the json.
      render :text => @json_result #@lsd_decisions.to_json }
    end
  end

  # Entrega las categorias y las decisiones asociadas a esa categoria, formato json.
  # requiere por GET.
  # => :locale  [en-US, es-MX]
  # => :disp    [iphone]
  # => :catid   [key de una de las categorias para desplegar sus checklists asociados]
  # => :sid     [codigo de sesion entregado en el login por webservice]
  def getdecisiontypes

    if verifyuser
      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      params[:sid] = (params[:sid].strip == "" ? nil : params[:sid].strip) #falta validar q este codigo exista con algun usuario y pertenezca a una sesion iphone
      params[:catid] = (params[:catid].strip == "" ? nil : params[:catid].strip)

      if !params[:locale].nil? && (params[:locale] == "en-US" || params[:locale] == "es-MX") && !params[:disp].nil? && params[:disp] == "iphone" && !params[:catid].nil? && !params[:sid].nil?
        @lsd_checklist = LsdChecklist.listAll(params[:locale])
        json_categories = ""

        for checklist in @lsd_checklist do
          if params[:catid].to_s == checklist.category_key
            json_categories += "{\"id\" : \"#{checklist.id}\", \"name\" : \"#{checklist.locale}\"}, "
          end
        end
        if json_categories != "" #se verifica si el id era correcto
          json_categories = "{\"result\" : [ #{json_categories[0, json_categories.length-2]} ], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
          @json_result = json_categories
        end
      end
      #create in the view the json.
      render :text => @json_result
    end
  end

  # Entrega las alternativas segun el id del decision_type seleccionado,
  # requiere por GET.
  # => :locale  [en-US, es-MX]
  # => :disp    [iphone]
  # => :check_id  [codigo_de_checklist] {se envia el codigo del checklist requerido}
  # => :sid     [codigo de sesion entregado en el login por webservice]
  def getalternatives

    if verifyuser

      #cambio pedido por voon, no mostrar codigo de error si no una salida vacia. jucachap 28 diciembre del 2009
      #@json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"
      @json_result = "{\"result\" : [], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\"}"

      params[:sid] = (params[:sid].strip == "" ? nil : params[:sid].strip) #falta validar q este codigo exista con algun usuario y pertenezca a una sesion iphone
      params[:check_id] = (params[:check_id].strip == "" ? nil : params[:check_id].strip)

      if !params[:locale].nil? && (params[:locale] == "en-US" || params[:locale] == "es-MX") && !params[:disp].nil? && params[:disp] == "iphone" && !params[:check_id].nil? && !params[:sid].nil?

        #checklist = LsdDecision.decisionChecklistId(params[:dec_id])
        checklist = LsdChecklist.find(:first, :conditions => "id = #{params[:check_id]}").nil? ? 0 : params[:check_id].to_i
        #checklist = params[:alt_id].to_i
        @alternatives = nil
        if(checklist>0)
          if(LsdChecklist.has_alternative(checklist)==1)
            @alternatives = LsdAlternative.find(:all, :conditions=>["lsd_checklists_id=#{checklist} AND status = '1'"], :order=>"`#{params[:locale]}` ASC")
          end
        end

        if !@alternatives.nil?
          json_alternatives = "{\"result\" : ["
          for alternative in @alternatives do
            json_alternatives += "{\"id\" : \"#{alternative.id}\", \"name\" : \"#{alternative[params[:locale]]}\"}, "
          end
          json_alternatives = json_alternatives[0, json_alternatives.length-2]+"], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\"}"
          @json_result = json_alternatives
        end
      end
      #create in the view the json.
      render :text => @json_result
    end
  end

  # Entrega las categorias de factores asociadas a un checklist id
  # requiere por GET:
  # => :locale  [en-US, es-MX]
  # => :disp    [iphone]
  # => :check_id  [codigo_de_checklist] {se envia el codigo del checklist requerido}
  # => :sid     [codigo de sesion entregado en el login por webservice]
  # January 7 / 2010, Deprecated. Webservice list of factors not need the category id.
  def getfactorcategories #Deprecated

    if verifyuser
      #cambio pedido por voon, no mostrar codigo de error si no una salida vacia. jucachap 28 diciembre del 2009
      #@json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"
      @json_result = "{\"result\" : [], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\"}"

      params[:sid] = (params[:sid].strip == "" ? nil : params[:sid].strip) #falta validar q este codigo exista con algun usuario y pertenezca a una sesion iphone
      params[:check_id] = (params[:check_id].strip == "" ? nil : params[:check_id].strip)

      if !params[:locale].nil? && (params[:locale] == "en-US" || params[:locale] == "es-MX") && !params[:disp].nil? && params[:disp] == "iphone" && !params[:check_id].nil? && !params[:sid].nil?

        checklist = LsdChecklist.find(:first, :conditions => "id = #{params[:check_id]}").nil? ? 0 : params[:check_id].to_i
        if(checklist>0)
          @locale = params[:locale]
          @factors = LsdFactorlist.returnFactorList(@locale, checklist)
          @checklistcategories = LsdChecklist.factorcategories(checklist).strip.split ","
          @categorynamesHash = Hash.new
          @factorsIdHash = Hash.new
          @factorsNameHash = Hash.new

          LsdFactorlist.factorHelpList(@categorynamesHash, @factorsIdHash, @factorsNameHash, @checklistcategories, @factors, @locale)
          json_factors = "{\"result\" : [ "

          for i in 0 .. @checklistcategories.size-1 do
            json_factors += "{\"id\" : \"#{@checklistcategories[i].to_s}\", \"name\" : \"#{@categorynamesHash[@checklistcategories[i]].to_s}\"}, "
          end
          @json_result = json_factors[0, json_factors.length-2] + " ], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
        end
      end
      #create in the view the json.
      render :text => @json_result
    end
  end

  # Entrega los factores segun el id del decision_type seleccionado y seguna el id de la categoria seleccionada
  # requiere por GET:
  # => :locale  [en-US, es-MX]
  # => :disp    [iphone]
  # => :check_id  [codigo_de_checklist] {se envia el codigo del checklist requerido} 
  # => :catid   [codigo_de_categoria] {se envia el codigo de la categoria requerida} #Deprecated
  # => :sid     [codigo de sesion entregado en el login por webservice]
  # January 7 / 2010. Param catid (factor category identifier) was erased.
  def getfactors

    if verifyuser
      #cambio pedido por voon, no mostrar codigo de error si no una lista vacia. jucachap 28 diciembre del 2009
      #@json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"
      @json_result = "{\"result\" : [], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\"}"

      if !params[:locale].nil? && (params[:locale] == "en-US" || params[:locale] == "es-MX") && !params[:disp].nil? && params[:disp] == "iphone" && !params[:check_id].nil? && params[:check_id].strip != "" && !params[:sid].nil? && params[:sid].strip != ""

        checklist = LsdChecklist.find(:first, :conditions => "id = #{params[:check_id]}").nil? ? 0 : params[:check_id].to_i

        if(checklist>0)
          @locale = params[:locale]
          @factors = LsdFactorlist.returnFactorList_ws(@locale, checklist)

          json_factors = "{\"result\" : [ "

          if !@factors.empty?
            for factor in @factors do
              json_factors += "{\"id\" : \"#{factor.id}\", \"name\" : \"#{factor.name}\"}, "
            end

            json_factors = json_factors[0, json_factors.length-2] + "], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
            @json_result = json_factors
          end
        end
      end
      #create in the view the json.
      render :text => @json_result
    end
  end

  # Entrega los factores asociados a una decision, con el id de lsd_decisionfactor (table), su nombre y el numero que
  # representa su importancia.
  # requiere por GET:
  # => :disp    [iphone]
  # => :dec_id  [codigo_de_la_decision_tomada] {se envia el codigo de la decision tomada}
  # => :sid     [codigo de sesion entregado en el login por webservice]

  def getfactorsimportance

    if verifyuser
      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if !params[:disp].nil? && params[:disp] == "iphone" && !params[:dec_id].nil? && params[:dec_id].strip != "" && !params[:sid].nil? && params[:sid].strip != ""
        @decisionId = params[:dec_id]
        @lsd_decisionfactorData = LsdDecisionfactor.listAll(@decisionId) #list of factors order by df_importance.

        if !@lsd_decisionfactorData.empty?

          @total_factors = @lsd_decisionfactorData.size
          @ids_factoralternatives = ""

          @json_result = "{ \"id\" : \"#{@lsd_decisionfactorData[0][:id].to_s}\", \"name\" : \"#{@lsd_decisionfactorData[0][:df_name]}\", \"importance\" : \"#{@lsd_decisionfactorData[0][:df_importance]}\" }, "
          @ids_factoralternatives += @lsd_decisionfactorData[0][:id].to_s
          count = 1
          for i in 1 .. @total_factors-1 do
            count += 1
            @json_result += "{ \"id\" : \"#{@lsd_decisionfactorData[i][:id].to_s}\", \"name\" : \"#{@lsd_decisionfactorData[i][:df_name]}\", \"importance\" : \"#{@lsd_decisionfactorData[i][:df_importance]}\" }, "
            @ids_factoralternatives += "|" + @lsd_decisionfactorData[i][:id].to_s
          end
          @json_result = "{\"result\" : [ " + @json_result[0, @json_result.length-2] + " ], \"edit\" : [ { \"actual_factors\" : \"|#{@ids_factoralternatives}\" } ], \"importance\" : [ { \"actualfactors\" : \"#{@ids_factoralternatives}\" } ], \"total_factors\" : \"#{count}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"

        end
      end
      render :text => @json_result
    end
  end

  # Entrega las alternativas asociadas a una decision, con el id de lsd_decisionalternative (table) y su nombre.
  # requiere por GET:
  # => :disp    [iphone]
  # => :dec_id  [codigo_de_la_decision_tomada] {se envia el codigo de la decision tomada}
  # => :sid     [codigo de sesion entregado en el login por webservice]

  def getmyalternatives

    if verifyuser
      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if !params[:disp].nil? && params[:disp] == "iphone" && !params[:dec_id].nil? && params[:dec_id].strip != "" && !params[:sid].nil? && params[:sid].strip != ""

      @lsd_decisionalternative = LsdDecisionalternative.listAll(params[:dec_id])

        if !@lsd_decisionalternative.empty?
          @json_result = ""
          @ids_decisionsalternatives = ""
          count = 0
          for decisionalternative in @lsd_decisionalternative do
            count += 1
            @json_result += "{ \"id\" : \"#{decisionalternative[:id].to_s}\", \"name\" : \"#{decisionalternative[:da_name].to_s}\" }, "
            @ids_decisionsalternatives += "|" + decisionalternative[:id].to_s
          end
          @json_result = "{\"result\" : [ " + @json_result[0, @json_result.length-2] + " ], \"edit\" : [ { \"actual_alternatives\" : \"#{@ids_decisionsalternatives}\" } ], \"total_alternatives\" : \"#{count}\",  \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
        end

      end
      render :text => @json_result
    end
  end

  # Entrega los scores de los factores asociados a una alternativa para una
  # decision.
  # requiere por GET:
  # => :disp    [iphone]
  # => :dec_id  [codigo_de_la_decision_tomada] {se envia el codigo de la decision tomada}
  # => :sid     [codigo de sesion entregado en el login por webservice]
  # => :alt_id  [codigo de la alternativa]

  def getmydecisionscorefactors

    if verifyuser
      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if !params[:disp].nil? && params[:disp] == "iphone" && !params[:dec_id].nil? && params[:dec_id].strip != "" && !params[:sid].nil? && params[:sid].strip != ""

        @decisionId = params[:dec_id]

        #@lsd_alternatives = LsdDecisionalternative.listAll(@decisionId)
        #jucachap, january 28 / 2010
        continue = true #verify if really exists the alt_id (id alternative)
        if LsdDecisionalternative.exists?(params[:alt_id])
          lsd_alternatives = LsdDecisionalternative.find(params[:alt_id])
        else
          continue = false
        end

        if continue and lsd_alternatives.lsd_decisions_id.to_s == params[:dec_id].to_s
          @lsd_decisionfactor = LsdDecisionfactor.listAll(@decisionId)

          @actualAlternative = params[:alt_id]
          @actualAlternative_name = LsdDecisionalternative.find(@actualAlternative).da_name

          #split factors scores
          @matchFactors_list = LsdDecisionscorefactor.getMatch(@actualAlternative, @decisionId)

          @matchFactors = @matchFactors_list.split(";") #factorid:score ; factorid:score ...
          @factorscores = Hash.new
          for i in 0 .. @matchFactors.size-1 do
            @temp = @matchFactors[i].split(":")  #factor_id : score
            @factorscores[@temp[0]] = @temp[1]
          end

          @fctrs = ""
          @fctrs_list = ""
          for val in @lsd_decisionfactor do
            @fctrs += "{ \"factor_id\" : \"#{val.id}\", \"factor_name\" : \"#{val.df_name}\", \"factor_score\" : \"" + @factorscores[val.id.to_s] + "\" }, "
            @fctrs_list += "|"+val.id.to_s
          end

          @json_result = "{ \"result\" : [ { \"alternative_name\" : \"#{@actualAlternative_name}\", \"factors\" : [ #{@fctrs[0, @fctrs.length-2]} ] } ], \"factors\" : \"#{@fctrs_list}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
        end
      end
      render :text => @json_result
    end
  end

  # Entrega los 10 factores mas usados por los usuarios
  # requiere por GET:
  # => :disp    [iphone]
  # => :sid     [codigo de sesion entregado en el login por webservice]
  # => :locale  [idioma (en-US, es-MX)]

  def gettoptenfactors

    if verifyuser
      @json_put = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if !params[:disp].nil? && params[:disp] == "iphone" && !params[:sid].nil? && params[:sid].strip != ""
        if !params[:check_id].nil? && params[:check_id].strip != ""
          @toptenfactors = LsdFactorlist.get_top10factorsbydecision(params[:check_id], params[:locale])
          #puts @toptenfactors.inspect

          @json_result = ""
          for factor in @toptenfactors do
            @json_result += "{ \"factor_total\" : \"#{factor.total}\", \"factor_id\" : \"#{factor.id}\", \"factor_name\" : \"#{factor.df_name}\" }, "
          end
          @json_put = "{\"result\" : [ #{@json_result[0, @json_result.size-2]} ], \"status\" : \"200\"}"
        else
          @json_result = "{\"result\" : \"\", \"status\" : \"200\", \"code\" : \"9\" }"
        end
      end

      render :text => @json_put
    end
  end

  # Entrega los recursos (paginas web) asociados a una decision
  # requiere por GET:
  # => :disp    [iphone]
  # => :sid     [codigo de sesion entregado en el login por webservice]
  # => :dec_id  [codigo_de_la_decision_tomada] {se envia el codigo de la decision tomada}

  def getresources
    if verifyuser 
    #entrega un archivo html           
      if !params[:disp].nil? && params[:disp] == "iphone" && !params[:dec_id].nil? && params[:dec_id].strip != "" && !params[:sid].nil? && params[:sid].strip != ""
        @lsd_check = LsdDecision.find(params[:dec_id], :select => "lsd_checklist_id")
        @checklist_resources = LsdResource.find(:all, :conditions => ["lsd_checklists_id = ?", @lsd_check.lsd_checklist_id])
        @checklist_commissions = LsdResource.listAllCommissionResources(@lsd_check.lsd_checklist_id)                
        
        render :layout => false 
        
      end
    end #end if verify
  end #end method

end #end class

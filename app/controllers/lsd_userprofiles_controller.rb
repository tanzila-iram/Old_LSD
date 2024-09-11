class LsdUserprofilesController < ApplicationController
  before_filter :verifyuser
  
  # GET /lsd_userprofiles
  # GET /lsd_userprofiles.xml
  def index
    redirect_to "/"
  end

  # GET /lsd_userprofiles/1
  # GET /lsd_userprofiles/1.xml
  def show
    redirect_to "/"
  end
  
  def client_promocode
    @lsd_promocode = LsdUserprofile.find_promocode(params[:promocode])       
    render :text => @lsd_promocode
  end

  # GET /lsd_userprofiles/new
  # GET /lsd_userprofiles/new.xml
  def new
    #if the session user has already user profile information redirect to show the information
    if(LsdUserprofile.existrecord(session[:user_id]))
      redirect_to lsd_userprofiles_path + "/show"
    else
      @lsd_userprofile = LsdUserprofile.new
      @user_login = session[:user_login]
      @jQuery="new_lsd_userprofile"
      
      @countries = LsdCountry.find(:all)
      
      #restrict to the user navegate the application
      @disable_navegation = 1
      
      @yearArray = Array.new
      LsdUserprofile.birthday_year(@yearArray)
      
      occupation_temp = Hash["opt_occupation_accounting_finance"=>"#{t 'section.Additional_Information.opt_occupation_accounting_finance'}",
                      "opt_occupation_advertising_public_relations"=>"#{t 'section.Additional_Information.opt_occupation_advertising_public_relations'}",
                      "opt_occupation_arts_entertainment_publishing"=>"#{t 'section.Additional_Information.opt_occupation_arts_entertainment_publishing'}",
                      "opt_occupation_banking_mortgage"=>"#{t 'section.Additional_Information.opt_occupation_banking_mortgage'}",
                      "opt_occupation_clerical_administrative"=>"#{t 'section.Additional_Information.opt_occupation_clerical_administrative'}",
                      "opt_occupation_construction_facilities"=>"#{t 'section.Additional_Information.opt_occupation_construction_facilities'}",
                      "opt_occupation_customer_service"=>"#{t 'section.Additional_Information.opt_occupation_customer_service'}",
                      "opt_occupation_education_training"=>"#{t 'section.Additional_Information.opt_occupation_education_training'}",
                      "opt_occupation_engineering_architecture"=>"#{t 'section.Additional_Information.opt_occupation_engineering_architecture'}",
                      "opt_occupation_government_military"=>"#{t 'section.Additional_Information.opt_occupation_government_military'}",
                      "opt_occupation_healthcare"=>"#{t 'section.Additional_Information.opt_occupation_healthcare'}",
                      "opt_occupation_hospitality_travel"=>"#{t 'section.Additional_Information.opt_occupation_hospitality_travel'}",
                      "opt_occupation_human_resources"=>"#{t 'section.Additional_Information.opt_occupation_human_resources'}",
                      "opt_occupation_insurance"=>"#{t 'section.Additional_Information.opt_occupation_insurance'}",
                      "opt_occupation_internet_new_media"=>"#{t 'section.Additional_Information.opt_occupation_internet_new_media'}",
                      "opt_occupation_law_enforcement_security"=>"#{t 'section.Additional_Information.opt_occupation_law_enforcement_security'}",
                      "opt_occupation_legal"=>"#{t 'section.Additional_Information.opt_occupation_legal'}",
                      "opt_occupation_management_consulting"=>"#{t 'section.Additional_Information.opt_occupation_management_consulting'}",
                      "opt_occupation_manufacturing_operations"=>"#{t 'section.Additional_Information.opt_occupation_manufacturing_operations'}",
                      "opt_occupation_marketing"=>"#{t 'section.Additional_Information.opt_occupation_marketing'}",
                      "opt_occupation_non_profit_volunteer"=>"#{t 'section.Additional_Information.opt_occupation_non_profit_volunteer'}",
                      "opt_occupation_pharmaceutical_biotech"=>"#{t 'section.Additional_Information.opt_occupation_pharmaceutical_biotech'}",
                      "opt_occupation_real_estate"=>"#{t 'section.Additional_Information.opt_occupation_real_estate'}",
                      "opt_occupation_restaurant_food_service"=>"#{t 'section.Additional_Information.opt_occupation_restaurant_food_service'}",
                      "opt_occupation_retail"=>"#{t 'section.Additional_Information.opt_occupation_retail'}",
                      "opt_occupation_sales"=>"#{t 'section.Additional_Information.opt_occupation_sales'}",
                      "opt_occupation_technology"=>"#{t 'section.Additional_Information.opt_occupation_technology'}",
                      "opt_occupation_telecommunications"=>"#{t 'section.Additional_Information.opt_occupation_telecommunications'}",
                      "opt_occupation_transportation_logistics"=>"#{t 'section.Additional_Information.opt_occupation_transportation_logistics'}",
                      "opt_occupation_student"=>"#{t 'section.Additional_Information.opt_occupation_student'}",
                      "opt_occupation_executive"=>"#{t 'section.Additional_Information.opt_occupation_executive'}",
                      "opt_occupation_manager"=>"#{t 'section.Additional_Information.opt_occupation_manager'}",
                      "opt_occupation_fullmother"=>"#{t 'section.Additional_Information.opt_occupation_fullmother'}",                      
                      "opt_occupation_other"=>"#{t 'section.Additional_Information.opt_occupation_other'}" ]
     @occupation = occupation_temp.sort_by {|k,v| v} #sort the hash min to max
    
      respond_to do |format|
        format.html # new.html.erb
      end
    end    
  end

  # GET /lsd_userprofiles/1/edit
  def edit
    @lsd_userprofile = LsdUserprofile.find(session[:user_id])
    @countries = LsdCountry.find(:all)
    @date_array = @lsd_userprofile.up_birthday.to_s(:db).split "-"
    @user_login = session[:user_login]
    
    @jQuery="edit_lsd_userprofile_#{session[:user_id]}"
    
    #allows the user navegate the application
    @disable_navegation = 0
    
    @yearArray = Array.new
    LsdUserprofile.birthday_year(@yearArray)
    
    occupation_temp = Hash["opt_occupation_accounting_finance"=>"#{t 'section.Additional_Information.opt_occupation_accounting_finance'}",
                      "opt_occupation_advertising_public_relations"=>"#{t 'section.Additional_Information.opt_occupation_advertising_public_relations'}",
                      "opt_occupation_arts_entertainment_publishing"=>"#{t 'section.Additional_Information.opt_occupation_arts_entertainment_publishing'}",
                      "opt_occupation_banking_mortgage"=>"#{t 'section.Additional_Information.opt_occupation_banking_mortgage'}",
                      "opt_occupation_clerical_administrative"=>"#{t 'section.Additional_Information.opt_occupation_clerical_administrative'}",
                      "opt_occupation_construction_facilities"=>"#{t 'section.Additional_Information.opt_occupation_construction_facilities'}",
                      "opt_occupation_customer_service"=>"#{t 'section.Additional_Information.opt_occupation_customer_service'}",
                      "opt_occupation_education_training"=>"#{t 'section.Additional_Information.opt_occupation_education_training'}",
                      "opt_occupation_engineering_architecture"=>"#{t 'section.Additional_Information.opt_occupation_engineering_architecture'}",
                      "opt_occupation_government_military"=>"#{t 'section.Additional_Information.opt_occupation_government_military'}",
                      "opt_occupation_healthcare"=>"#{t 'section.Additional_Information.opt_occupation_healthcare'}",
                      "opt_occupation_hospitality_travel"=>"#{t 'section.Additional_Information.opt_occupation_hospitality_travel'}",
                      "opt_occupation_human_resources"=>"#{t 'section.Additional_Information.opt_occupation_human_resources'}",
                      "opt_occupation_insurance"=>"#{t 'section.Additional_Information.opt_occupation_insurance'}",
                      "opt_occupation_internet_new_media"=>"#{t 'section.Additional_Information.opt_occupation_internet_new_media'}",
                      "opt_occupation_law_enforcement_security"=>"#{t 'section.Additional_Information.opt_occupation_law_enforcement_security'}",
                      "opt_occupation_legal"=>"#{t 'section.Additional_Information.opt_occupation_legal'}",
                      "opt_occupation_management_consulting"=>"#{t 'section.Additional_Information.opt_occupation_management_consulting'}",
                      "opt_occupation_manufacturing_operations"=>"#{t 'section.Additional_Information.opt_occupation_manufacturing_operations'}",
                      "opt_occupation_marketing"=>"#{t 'section.Additional_Information.opt_occupation_marketing'}",
                      "opt_occupation_non_profit_volunteer"=>"#{t 'section.Additional_Information.opt_occupation_non_profit_volunteer'}",
                      "opt_occupation_pharmaceutical_biotech"=>"#{t 'section.Additional_Information.opt_occupation_pharmaceutical_biotech'}",
                      "opt_occupation_real_estate"=>"#{t 'section.Additional_Information.opt_occupation_real_estate'}",
                      "opt_occupation_restaurant_food_service"=>"#{t 'section.Additional_Information.opt_occupation_restaurant_food_service'}",
                      "opt_occupation_retail"=>"#{t 'section.Additional_Information.opt_occupation_retail'}",
                      "opt_occupation_sales"=>"#{t 'section.Additional_Information.opt_occupation_sales'}",
                      "opt_occupation_technology"=>"#{t 'section.Additional_Information.opt_occupation_technology'}",
                      "opt_occupation_telecommunications"=>"#{t 'section.Additional_Information.opt_occupation_telecommunications'}",
                      "opt_occupation_transportation_logistics"=>"#{t 'section.Additional_Information.opt_occupation_transportation_logistics'}",
                      "opt_occupation_student"=>"#{t 'section.Additional_Information.opt_occupation_student'}",
                      "opt_occupation_executive"=>"#{t 'section.Additional_Information.opt_occupation_executive'}",
                      "opt_occupation_manager"=>"#{t 'section.Additional_Information.opt_occupation_manager'}",
                      "opt_occupation_fullmother"=>"#{t 'section.Additional_Information.opt_occupation_fullmother'}",                      
                      "opt_occupation_other"=>"#{t 'section.Additional_Information.opt_occupation_other'}" ]
    @occupation = occupation_temp.sort_by {|k,v| v} #sort the hash min to max

    #identifier if facebook connect exists
    @lsd_user = LsdUser.find(session[:user_id])
    @put_button_link_accounts = (@lsd_user.facebook_user_id.nil? || @lsd_user.facebook_user_id.to_s == "" ? true : false)
    
  end

  # POST /lsd_userprofiles
  # POST /lsd_userprofiles.xml
  def create            
#    if(params[:up_own_question].strip != "")
#      params[:lsd_userprofile][:up_question] = params[:up_own_question]
#    end    
    if(params[:lsd_userprofile][:up_education]!="opt_education_college")
       params[:lsd_userprofile][:up_collegeyear] = ""
    end
    #params[:lsd_userprofile][:up_birthday]="'"+params[:birthday_year]+"/"+params[:birthday_month]+"/"+params[:birthday_day]+"'"
    @lsd_userprofile = LsdUserprofile.new(params[:lsd_userprofile])     
    @lsd_userprofile.id=session[:user_id]    
    
    if(params[:change_password].strip != "" && params[:password_confirmation].strip != "")
       @lsd_user = LsdUser.find(session[:user_id])
       @user_hash = Hash.new
       @user_hash["pswd"] = params[:change_password]
       @user_hash["login"] = @lsd_user.login
       @user_hash["salt"] = ""
             
       @lsd_user.user_password = LsdUser.encrypt_updatepswd(@user_hash)
       @lsd_user.salt = @user_hash["salt"]
       @lsd_user.save(false) #does not do validations
    end
    
    respond_to do |format|
      if @lsd_userprofile.save        
        session[:locale] = params[:lsd_userprofile][:up_language]        
        session[:user_publicname] = params[:lsd_userprofile][:up_publicname]
        session[:user_codepromo] = params[:lsd_userprofile][:up_promo_code]
        
        cookies[:lang_token] = { :value => "#{session[:locale]}", :expires => 2.weeks.from_now.utc }
        cookies[:blog_token] = { :value => "#{session[:user_publicname]}&&#{session[:user_id]}", :expires => 1.week.from_now.utc } #for blog user identification        
        
        if(params[:fillprofile]=="1")
          format.html { redirect_to lsd_lifeprofiles_path }
        else
          format.html { redirect_to lsd_decisions_path }
        end
      else
        format.html { render :action => "new" }
      end
    end
  end

  # PUT /lsd_userprofiles/1
  # PUT /lsd_userprofiles/1.xml
  def update    
    @lsd_userprofile = LsdUserprofile.find(session[:user_id])
    #params[:lsd_userprofile][:up_birthday]="'"+params[:birthday_month]+"/"+params[:birthday_day]+"/"+params[:birthday_year]+"'"
#    if(params[:up_own_question].strip != "")
#      params[:lsd_userprofile][:up_question] = params[:up_own_question]
#    end
    if(params[:lsd_userprofile][:up_education]!="opt_education_college")
       params[:lsd_userprofile][:up_collegeyear] = ""
    end
    respond_to do |format|
      if @lsd_userprofile.update_attributes(params[:lsd_userprofile])        
        session[:user_publicname] = params[:lsd_userprofile][:up_publicname]        
        session[:locale] = params[:lsd_userprofile][:up_language]        
        cookies[:lang_token] = { :value => "#{session[:locale]}", :expires => 2.weeks.from_now.utc }        
        cookies[:blog_token] = { :value => "#{session[:user_publicname]}&&#{session[:user_id]}", :expires => 1.week.from_now.utc } #for blog user identification
        
        if(params[:change_password].strip != "" && params[:password_confirmation].strip != "")
            @lsd_user = LsdUser.find(session[:user_id])
            @user_hash = Hash.new
            @user_hash["pswd"] = params[:change_password]
            @user_hash["login"] = @lsd_user.login
            @user_hash["salt"] = ""
             
            @lsd_user.user_password = LsdUser.encrypt_updatepswd(@user_hash)
            @lsd_user.salt = @user_hash["salt"]
            if(@lsd_user.save(false)) #does not do validations
              LsdEmailer.deliver_sendchangepassword(@lsd_user.login, @lsd_user.login, params[:change_password], (t 'Emailer.changepassword.txt_changenote'), session[:locale])
            end
        end
        format.html { redirect_to lsd_decisions_path }
      else
        format.html { render :action => "edit" }
      end
    end
  end

  # DELETE /lsd_userprofiles/1
  # DELETE /lsd_userprofiles/1.xml
  def destroy
    @lsd_userprofile = LsdUserprofile.find(session[:user_id])
    @lsd_userprofile.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_userprofiles_url) }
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

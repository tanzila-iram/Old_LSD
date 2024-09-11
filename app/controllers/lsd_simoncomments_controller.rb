class LsdSimoncommentsController < ApplicationController
  #before_filter :verifyuser
  
  # GET /lsd_goals
  def index
    #redirect_to "/"\
    respond_to do |format|
      format.html { render :text => "Controlador de Simon Comments (Foro)" }#"You like this decision!" }
    end
  end
  
  # GET /lsd_goals/1
  def show
    redirect_to "/"
  end  

  # GET /lsd_goals/new
  def new
    redirect_to "/"
  end

  # GET /lsd_goals/1/edit
  def edit
    redirect_to "/"
  end

  # POST /lsd_goals
  def create
    
    (params[:lsd_simoncomments][:sc_ownersimon] = 1) if session[:user_id].to_i == 10
    #Convertir caracteres especiales en html entities
    params[:lsd_simoncomments][:sc_publicname] = ERB::Util.h(params[:lsd_simoncomments][:sc_publicname])
    params[:lsd_simoncomments][:sc_message] = CGI::escapeHTML(params[:lsd_simoncomments][:sc_message])
    #idioma
    params[:lsd_simoncomments][:locale] = I18n.locale
    @lsd_simoncomment = LsdSimoncomment.new(params[:lsd_simoncomments])

    resp = ""
    if @lsd_simoncomment.save
      resp = "<table width=\"690\">
                <tr>
                  <td>#{"<img src=\"/images/simon1.gif\">" if @lsd_simoncomment.sc_ownersimon.to_i == 1}
                      <strong>#{@lsd_simoncomment.sc_publicname}</strong><br />
                      <small>one second ago</small>
                  </td>
                </tr>
                <tr>
                  <td class=\"table_comments\">#{@lsd_simoncomment.sc_message}</td>
                </tr>
              </table>"
    else
      resp = "error"
    end

    respond_to do |format|
      format.html { render :text => resp }#"You like this decision!" }
    end
  end

  # PUT /lsd_goals/1
  def update
    #
  end

  # DELETE /lsd_goals/1
  def destroy

    @lsd_simoncomment = LsdSimoncomment.find(params[:id])
    @lsd_simoncomment.destroy

    respond_to do |format|
      format.html { redirect_to "/community-decisions/simonites-say#content_foro" }
    end
  end
  

  #---------------------------------------------------------------------------------------------------------------------------    
  private
  #verify if the user session exist. If nor go to home
  def verifyuser 
    check = LsdUser.checkSession(session[:user_id], (t 'Emailer.simonURL'))
    if( check == 0)
      "" 
    else
      flash[:checksession]=1 
      redirect_to (check)
    end    
     
  end #end controller 
  
end

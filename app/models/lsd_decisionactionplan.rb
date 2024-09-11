class LsdDecisionactionplan < ActiveRecord::Base
  
  def self.deserialize(db_string)
     Marshal.restore(db_string) #restore(db_string)
  end
  
  def self.doHash(params,what_arr,when_arr,who_arr,status_arr,action)
    if(action==1)#edit
      what_arr["w_0"]=params[:what1]
      when_arr["w_0"]=params[:when1]
      who_arr["w_0"]=params[:who1]
      status_arr["w_0"]=params[:status1]
    else #create
      what_arr["w_0"]=params[:lsd_decisionactionplan][:ap_what]
      when_arr["w_0"]=params[:lsd_decisionactionplan][:ap_when]
      who_arr["w_0"]=params[:lsd_decisionactionplan][:ap_who]
      status_arr["w_0"]=params[:lsd_decisionactionplan][:ap_status]
    end
    
    for i in 2 .. 10
      if(params[:"what#{i}"].strip != "" && params[:"who#{i}"].strip != "" && params[:"when#{i}"].strip != "")
        what_arr["w_#{i-1}"] = params[:"what#{i}"]
        who_arr["w_#{i-1}"] = params[:"who#{i}"]
        when_arr["w_#{i-1}"] = params[:"when#{i}"]
        status_arr["w_#{i-1}"] = params[:"status#{i}"]
      end  
    end

  end #end do hash method
  
end

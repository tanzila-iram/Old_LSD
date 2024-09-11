class LsdDecision < ActiveRecord::Base
  #Last user dicision id insert
  after_save :returnLastDecisionId
   
 #return the decision Id for storing in session
  def returnLastDecisionId
    id
  end

  #call store procedure to copy a decision from my tools
  def self.duplicatedecision(id,tools,existfactors)
    LsdDecision.transaction do
      ActiveRecord::Base.connection.execute("call duplicatedecision (#{id}, #{tools}, #{existfactors})")    
      find(:last, :select => "id").id      
    end    
  end 
  
  #call store procedure to copy a decision from my decisions or decision summary
  def self.duplicatedecision_complete(id, existfactors)
    LsdDecision.transaction do
      ActiveRecord::Base.connection.execute("call duplicatedecision_complete (#{id}, #{existfactors})")    
      find(:last, :select => "id").id      
    end    
  end 
  
  #call store procedure to copy a decision from decision profile and all alternatives
  def self.duplicatedecision_profile_plus_alternatives(id, importance, name, objective, existsfactors)
    LsdDecision.transaction do
      ActiveRecord::Base.connection.execute("call duplicatedecision_profile_plus_alternatives (#{id}, \"#{name}\", \"#{importance}\", \"#{objective}\", #{existsfactors})")
      find(:last, :select => "id").id      
    end    
  end
  
  #call store procedure to copy a decision from decision profile
  def self.duplicatedecision_profile_only(id, checklist, importance, name, objective)
    LsdDecision.transaction do
      ActiveRecord::Base.connection.execute("call duplicatedecision_profile_only (#{id}, \"#{name}\", #{checklist}, \"#{importance}\", \"#{objective}\")")
      find(:last, :select => "id").id      
    end    
  end
  
  #update the selected tools field
  def self.updateTools(tools, decision)    
    temp = (tools == "'chk_selectedtools_all'") ? "'chk_selectedtools_myscores,chk_selectedtools_mylifematch,chk_selectedtools_mypointsofview'" : tools
    LsdDecision.update_all("d_selectedtools = #{tools}, d_selectedtools_text=#{temp}", "id=#{decision}")
  end
  
  #update blocked field  --> always update to 1
  def self.closeDecision(userid)
    LsdDecision.update_all("d_blocked = 1", "lsd_users_id=#{userid} and d_selectedtools_text LIKE '%chk_selectedtools_mylifematch%'")
  end
  #update blocked decisionid  --> always update to 0
  def self.openDecision(decisionid)
    LsdDecision.update_all("d_blocked = 0", "id=#{decisionid}")
  end
  
  #list all user session decisions
  def self.userDecisions(userid, orderby)
    order = (orderby=="name")? "ASC":"DESC"
    res = LsdDecision.find_by_sql(["SELECT * FROM lsd_decisions WHERE lsd_users_id = #{userid} ORDER BY d_#{orderby} #{order}"]) 
    res ? res : nil
  end

  #jucachap, list all user session decisions
  def self.userDecisions_ws(userid)
    res = LsdDecision.find_by_sql(["SELECT * FROM lsd_decisions WHERE lsd_users_id = #{userid} AND d_selectedtools = 'chk_selectedtools_myscores' ORDER BY d_completedate DESC"])
    res ? res : nil
  end

  #get a decision data
  def self.decisionTools(decisionid)    
    res = LsdDecision.find_by_sql(["SELECT d_selectedtools_text FROM lsd_decisions WHERE id = "+decisionid.to_s]) 
    res ? res[0][:d_selectedtools_text] : nil
  end

  #returns the hide tools for menus
  def self.hidetools(decisionid, hiddentools)
    #retrieve selected tools
    @temp = LsdDecision.decisionTools(decisionid)
    selected_tools = @temp.split ","

    #inicialize hide value
    hiddentools["hide_scores"] = 0
    hiddentools["hide_lifematch"] = 0
    hiddentools["hide_pointofview"] = 0

    #set hidden tools value
    if(!selected_tools.include?("chk_selectedtools_myscores"))
      hiddentools["hide_scores"] = 1
    end
    if(!selected_tools.include?("chk_selectedtools_mylifematch"))
      hiddentools["hide_lifematch"] = 1
    end
    if(!selected_tools.include?("chk_selectedtools_mypointsofview"))
      hiddentools["hide_pointofview"] = 1
    end
  end
  
  #retunr Simon's Bubble text
  def self.simonBubble(userid,importance,recommendedtool)
    style = LsdDecisionstyle.getdecisionstyle(userid).to_s
    
    case importance
      when "opt_importance_very_important"
        then case style
            when "opt_decisionstyle_analytical" then recommendedtool["bubble"]="decisiontool_analytical_veryimportant"
                                                     recommendedtool["tool"]="lifematch"
            when "opt_decisionstyle_balanced"  then recommendedtool["bubble"]="decisiontool_balanced_veryimportant"
                                                    recommendedtool["tool"]="lifematch"
            when "opt_decisionstyle_intuitive" then recommendedtool["bubble"]="decisiontool_intuitive_veryimportant"
            else
              recommendedtool["bubble"]="decisiontool_veryimportant"
            end #end case style
      when "opt_importance_important" 
        then case style
            when "opt_decisionstyle_analytical" then recommendedtool["bubble"]="decisiontool_analytical_important"
                                                     recommendedtool["tool"]="lifematch"
            when "opt_decisionstyle_balanced"  then recommendedtool["bubble"]="decisiontool_balanced_important"
                                                    recommendedtool["tool"]="lifematch"
            when "opt_decisionstyle_intuitive" then recommendedtool["bubble"]="decisiontool_intuitive_important"
            else
              recommendedtool["bubble"]="decisiontool_important"
            end #end case style
      when "opt_importance_somewhat_important"
        then case style
            when "opt_decisionstyle_analytical" then recommendedtool["bubble"]="decisiontool_analytical_somewhatimportant"
                                                     recommendedtool["tool"]="pointsofview"
            when "opt_decisionstyle_balanced"  then recommendedtool["bubble"]="decisiontool_balanced_somewhatimportant"
                                                    recommendedtool["tool"]="pointsofview"
            when "opt_decisionstyle_intuitive" then recommendedtool["bubble"]="decisiontool_intuitive_somewhatimportant"
                                                    recommendedtool["tool"]="pointsofview"
            else
              recommendedtool["bubble"]="decisiontool_somewhatimportant"
              recommendedtool["tool"]="pointsofview"
            end #end case style
    end #end case importance
    
    
  end #end method
  
  #verify if life match is enabled
  def self.verifyLifematch(decisionid, hidden_tools, userid)
    @lifematch_tool = LsdLifeprofilehistory.getdecisionHistory(decisionid)
    @ds = LsdDecisionstyle.getresumerecord(userid)
    
    hidden_tools["hide_scores"] = 0
    hidden_tools["hide_lifematch"] = 0
    hidden_tools["hide_pointofview"] = 0
    if(@lifematch_tool.goals.to_s == "" || @lifematch_tool.currentsituations.to_s == "" || @lifematch_tool.activities.to_s == "" || @lifematch_tool.personalitytype.to_s == "" || @ds.nil?)
      if(LsdGoal.countrecords(userid)>0 && LsdCurrentsituation.countrecords(userid)>0 && LsdPersonalitytype.countrecords(userid)>0 && LsdFavoriteactivity.countrecords(userid)>0 && !@ds.nil?)
        temp = Hash.new
        temp[:foo]="1"
        LsdLifeprofilehistory.updateHistory(userid, decisionid, temp)
      else
        hidden_tools["hide_lifematch"]=1
      end
    end    
  end
  
  
  #review all data for match life profile
  def self.verifyLifeMatch_data(decision)
    (LsdDecisionmatchgoal.existrecord_fordecision(decision) && LsdDecisionmatchsituation.existrecord_fordecision(decision) && LsdDecisionmatchpersonality.existrecord_fordecision(decision) && LsdDecisionmatchactivity.existrecord_fordecision(decision))
  end
  
  #section comeback option
  def goto_url(seccioncomeback)
    if (seccioncomeback == "none")
      lsd_decisionalternatives_path + "/new"
    else
      seccioncomeback
    end
  end
  
  #list all user session decisions
  def self.decisionresume(decisionid)    
    res = LsdDecision.find(decisionid)
    res ? res : nil
  end
    
  #update started field  --> always set to 1 Called from alternatives
  def self.updateStarted(decision)
    LsdDecision.update_all('d_started = 1', 'id='+decision.to_s)
  end
  
  #update come back
  def self.updateComeback(section, decision)
    LsdDecision.update_all('d_seccioncomeback = '+ section, "id=#{decision}")
  end
  
  #update section created: for know the navigation left bar options, section is a number
  #0:decicion profile, 1:tools, 2:alternatives, 3:factors, 4:decision check, 
  #5: myscores
  #6: match goals, 7: match situation, 8:match personality, 9: match activities
  #10: points of view, 11: simon says, 12: summary, 13: share and save
  #14: checklist id
  def self.updateSectionCreated(section, decision)    
    LsdDecision.update_all("d_seccioncreated = '#{section.join(";")}'", "id=#{decision}")    
  end
  
  #update new selected tools array
  #0: scores, 1: life match, 2:points_of_view
  def self.updateDecisionNewTools(selectedtools, decision)    
    LsdDecision.update_all("d_newselectedtool = '#{selectedtools.join(";")}'", "id=#{decision}")    
  end
  
  #update decision public state  
  def self.updateDecisionToPrivate(decision)    
    LsdDecision.update_all("d_public = 0", "id=#{decision}")    
  end
  
  #get a decision seccion created
  def self.decisionSectionCreated_and_newtools(decisionid)
    res = find_by_sql(["SELECT d_seccioncreated, d_newselectedtool FROM lsd_decisions WHERE id = #{decisionid}"]) 
    res[0]
  end
  
 #update the decision with selected alternative id
  def self.updateSelectedAlternative(decision, alternative, tie)
    LsdDecision.update_all("d_bestoption = #{alternative}, d_bestoption_tie = '#{tie}', d_completedate='#{DateTime.now}'", 'id='+decision.to_s)
  end
  
  #update the decision with selected alternative id
  # Esto se actualiza cuando se elimina la altenativa que se SIMON recomendo
  def self.removeSelectedAlternative(decision, alternative)
    LsdDecision.update_all("d_bestoption = #{0}, d_bestoption_tie = 'foo', d_completedate=d_creationdate", "id=#{decision} and d_bestoption=#{alternative}")
  end
  
  #retrieve the alternative totals /  and factors total: total_factors
  def self.retrieveTotals(total, total_factors, actualfactors, factor_importance, total_s, total_m, total_p, name, decision, activetools)                
    @toolsweights = Hash.new
    totalfactors = actualfactors.size
    LsdDecision.calculateWeights(decision,totalfactors,@toolsweights,activetools)
    
    if activetools.include?("chk_selectedtools_myscores")
      scoreFactors = LsdDecisionscorefactor.listAll(decision)
      if !scoreFactors.nil?
        i=55
        for alternative in scoreFactors do
            alternative_weight = (alternative.dsf_total.to_f/(totalfactors*(totalfactors+1)/2))/5 #ponderacion
            subtotal = (alternative_weight * @toolsweights["scores"])+(i*0.00000000000001)
            
            total["#{alternative.lsd_decisionalternatives_id}"] = total["#{alternative.lsd_decisionalternatives_id}"] + subtotal
            total_s["#{alternative.lsd_decisionalternatives_id}"] = subtotal #alternative_weight
            #allows check each value
           # total_s["#{alternative.lsd_decisionalternatives_id}_txt"] = "#{alternative.dsf_total} -- #{totalfactors*(totalfactors+1)/2} -- #{@toolsweights["scores"]} -- #{subtotal} -- #{alternative_weight}" #alternative_weight
            i+=1
        end
        total_s["percentage"] = @toolsweights["scores"]
        #for score factors detail
        if(total_factors.size>0)
          for factorlist in scoreFactors do
            factorscores = factorlist.dsf_factorscores.split ";"
            for factorscore in factorscores do
              factors_array = factorscore.split ":"
              if(actualfactors.include?(factors_array[0].to_i))
                total_factors["#{factorlist.lsd_decisionalternatives_id}_#{factors_array[0]}"] = factor_importance["#{factors_array[0]}"]*factors_array[1].to_i
                #total_factors["#{factors_array[0]}"] = total_factors["#{factors_array[0]}"] + (factors_array[1]=="" ? 0 : (factor_importance["#{factors_array[0]}"]*factors_array[1].to_i))
              end
            end
          end
        end #end if total_factors exist
      end #end score factors
    end #if tool is selected
    
    if activetools.include?("chk_selectedtools_mylifematch") 
      lifeMatch = LsdDecisionlifematch.listAll(decision)
      if !lifeMatch.nil?
        for alternative in lifeMatch do
            subtotal_goals = (alternative.dlm_goals_total.to_f/@toolsweights["goals_ponderate"])*@toolsweights["goals"]
            subtotal_situation = (alternative.dlm_situation_total.to_f/@toolsweights["situation_ponderate"])*@toolsweights["situation"]
            subtotal_personality = (alternative.dlm_personality_total.to_f/@toolsweights["personality_ponderate"])*@toolsweights["personality"]
            subtotal_activities = (alternative.dlm_activities_total.to_f/@toolsweights["activities_ponderate"])*@toolsweights["activities"]
            
            total["#{alternative.lsd_decisionalternative_id}"] = total["#{alternative.lsd_decisionalternative_id}"] + (subtotal_goals+subtotal_situation+subtotal_personality+subtotal_activities)           
            total_m["#{alternative.lsd_decisionalternative_id}"] = subtotal_goals+subtotal_situation+subtotal_personality+subtotal_activities #alternative.dlm_goals_total.to_i+alternative.dlm_situation_total.to_i+alternative.dlm_personality_total.to_i+alternative.dlm_activities_total.to_i
            
            #store sub-tool totals 
            total_m["#{alternative.lsd_decisionalternative_id}_goal"] = alternative.dlm_goals_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_situation"] = alternative.dlm_situation_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_personality"] = alternative.dlm_personality_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_activity"] = alternative.dlm_activities_total.to_i          
            
            total_m["#{alternative.lsd_decisionalternative_id}_goal_txt"] = "#{subtotal_goals}  #{@toolsweights["goals"]}" #alternative.dlm_goals_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_situation_txt"] = "#{subtotal_situation}  #{@toolsweights["situation"]}" #alternative.dlm_situation_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_personality_txt"] = "#{subtotal_personality}  #{@toolsweights["personality"]}" #alternative.dlm_personality_total.to_i
            total_m["#{alternative.lsd_decisionalternative_id}_activity_txt"] = "#{subtotal_activities}  #{@toolsweights["activities"]}" #alternative.dlm_activities_total.to_i          
        end
        total_m["percentage"] = @toolsweights["goals"]+@toolsweights["situation"]+@toolsweights["activities"]+@toolsweights["personality"]
        total_m["lifematch"] = @toolsweights["lifematch_txt"]
      end  #end life match
    end #if tool is selected
    
    if activetools.include?("chk_selectedtools_mypointsofview") 
      pointofView = LsdDecisionpointofview.listAll(decision)
      if !pointofView.nil?
        for alternative in pointofView do            
            subtotal = (alternative.dpv_total.to_f/20)*@toolsweights["mypoints"]
            total["#{alternative.lsd_decisionalternatives_id}"] = total["#{alternative.lsd_decisionalternatives_id}"] + subtotal
            total_p["#{alternative.lsd_decisionalternatives_id}"] = subtotal #alternative.dpv_total.to_i
            #total_p["#{alternative.lsd_decisionalternatives_id}_txt"] = "#{alternative.dpv_total}--#{@toolsweights["mypoints"]}" #alternative.dpv_total.to_i
            
            #store point of view totals 
            points = alternative.dpv_match.split ":"
            total_p["#{alternative.lsd_decisionalternatives_id}_facts"] = (points.include?("facts")?5:0)
            total_p["#{alternative.lsd_decisionalternatives_id}_feelings"] = (points.include?("feelings")?5:0)
            total_p["#{alternative.lsd_decisionalternatives_id}_pessimistic"] = (points.include?("pessimistic")?5:0)
            total_p["#{alternative.lsd_decisionalternatives_id}_optimistic"] = (points.include?("optimistic")?5:0)
        end
      end #end points of view
      total_p["percentage"] = @toolsweights["mypoints"]
    end #if tool is selected
  end #end def
  
  #calculate score totals for summary
  def self.calculateSummaryScores(total_scores,star_scores,min_to_max,factorsScore,factorsSort,url_images)
      total_scores[0] += factorsScore["#{min_to_max[min_to_max.size-1][0]}"]
      total_scores[1] += factorsScore["#{min_to_max[min_to_max.size-2][0]}"]
      total_scores[2] += (min_to_max.size-3 >= 0 ? factorsScore["#{min_to_max[min_to_max.size-3][0]}"] : 0)
      max = total_scores[0] 
      star_scores[1] = star_scores[2] = ""
      star_scores[0] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
      if total_scores[1]>=max
        max = total_scores[1]
        star_scores[0] = (total_scores[1]==total_scores[0])?"<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />":""
        star_scores[1] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
      end
      if total_scores[2]>=max
        max = total_scores[2]
        star_scores[0] = (total_scores[2]==total_scores[0])?"<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />":""
        star_scores[1] = (total_scores[2]==total_scores[1])?"<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />":""
        star_scores[2] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
      end    
  end
  
  #calculate life match totals for summary
  def self.calculateSummaryLifeMatch(total_life,star_life,min_to_max,lifematch,url_images)
      total_life[0] += lifematch["#{min_to_max[min_to_max.size-1][0]}"]
      total_life[1] += lifematch["#{min_to_max[min_to_max.size-2][0]}"]
      total_life[2] += (min_to_max.size-3 >= 0 ? lifematch["#{min_to_max[min_to_max.size-3][0]}"] : 0)
      max = total_life[0] 
      star_life[1] = star_life[2] = ""
      star_life[0] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
      if total_life[1]>=max
        max = total_life[1]
        star_life[0] = (total_life[1]==total_life[0])?"<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />":""
        star_life[1] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
      end
      if total_life[2]>=max
        max = total_life[2]
        star_life[0] = (total_life[2]==total_life[0])?"<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />":""
        star_life[1] = (total_life[2]==total_life[1])?"<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />":""
        star_life[2] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
      end   
  end

  #calculate Points of View totals for summary
  def self.calculateSummaryPointsofView(total_points,star_points,min_to_max,pointsofView,url_images)
      total_points[0] += pointsofView["#{min_to_max[min_to_max.size-1][0]}"]
      total_points[1] += pointsofView["#{min_to_max[min_to_max.size-2][0]}"]
      total_points[2] +=(min_to_max.size-3 >= 0 ? pointsofView["#{min_to_max[min_to_max.size-3][0]}"] : 0)
      max = total_points[0]
      star_points[0] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
      star_points[1] = star_points[2] = ""
      if total_points[1]>=max
        max = total_points[1]
        star_points[0] = (total_points[1]==total_points[0])?"<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />":""
        star_points[1] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
      end
      if total_points[2]>=max
        max = total_points[2]
        star_points[0] = (total_points[2]==total_points[0])?"<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />":""
        star_points[1] = (total_points[2]==total_points[1])?"<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />":""
        star_points[2] = "<img src=\"#{url_images}images/small_red_star.gif\" width=\"15\" height=\"15\" border=\"0\" />"
      end
  end
  
  #select best alternative
  def self.selectBestOption(total, alternativebestOption)
    temp = total.sort_by {|k,v| v} #sort the hash min to max
    temp_size = temp.size-1
    tie = temp[temp_size][0].to_s
    alternativeSelected = temp[temp_size][0]
    (temp_size-1).downto(0) do |i|
      if(temp[i][1] == temp[temp_size][1])
        tie = tie + ":" + temp[i][0]
        alternativeSelected = -1
        break        
      end      
    end
    alternativebestOption["alternativeSelected"] = alternativeSelected.to_i
    alternativebestOption["alternativesTie"] = tie    
  end

  #calculate each tool weight
  def self.calculateWeights(decision_id,totalFactors,toolsweights,tools)
    if tools.include?("chk_selectedtools_mylifematch")
      lifeprofile_history=LsdLifeprofilehistory.getdecisionHistory(decision_id)
      g = lifeprofile_history.total_goals
      cs = lifeprofile_history.total_currentsituations      
      fa = lifeprofile_history.total_activities
           
      temp = LsdDecisionmatchpersonality.listAll(decision_id)
      pt = temp.dmp_bestfit == 0 ? (temp.dmp_goodfit == 0 ? 0:1):1 #if any one !=0 then pt=>1
      
      toolsweights["goals_ponderate"]=g*(g+1)/2
      toolsweights["situation_ponderate"]=cs*(cs+1)/2
      toolsweights["activities_ponderate"]=fa*(fa+1)/2
      toolsweights["personality_ponderate"]=3.0
    else
      toolsweights["goals"]=0.0
      toolsweights["situation"]=0.0
      toolsweights["activities"]=0.0
      toolsweights["personality"]=0.0
      toolsweights["goals_ponderate"]=1.0
      toolsweights["situation_ponderate"]=1.0
      toolsweights["activities_ponderate"]=1.0
      toolsweights["personality_ponderate"]=1.0
    end
    
    @weights = Hash.new
    LsdDecision.weightsTable_lifematch(@weights)
    #my scores tool : consider the use of my life profile tool
    if tools.include?("chk_selectedtools_myscores")
      if tools.include?("chk_selectedtools_mylifematch") || tools.include?("chk_selectedtools_mypointsofview")
          if totalFactors>0 && totalFactors<=3
            toolsweights["scores"]=33.3333333333333
            if tools.include?("chk_selectedtools_mylifematch")
              toolsweights["goals"]=@weights["ga_3_#{g}"]
              toolsweights["situation"]=@weights["s_3_#{cs}"]
              toolsweights["activities"]=@weights["ga_3_#{fa}"]
              toolsweights["personality"]=@weights["p_3_#{pt}"]
            else
              toolsweights["scores"]=44.3333333333333
            end
          else
            if totalFactors <=7          
              toolsweights["scores"]=38.8888888888889
              if tools.include?("chk_selectedtools_mylifematch")
                toolsweights["goals"]=@weights["ga_7_#{g}"]
                toolsweights["situation"]=@weights["s_7_#{cs}"]
                toolsweights["activities"]=@weights["ga_7_#{fa}"]
                toolsweights["personality"]=@weights["p_7_#{pt}"]
              else
                toolsweights["scores"]=50.7704166666667
              end
            else
              if totalFactors <=11
                toolsweights["scores"]=44.4444444444444
                if tools.include?("chk_selectedtools_mylifematch")
                  toolsweights["goals"]=@weights["ga_11_#{g}"]
                  toolsweights["situation"]=@weights["s_11_#{cs}"]
                  toolsweights["activities"]=@weights["ga_11_#{fa}"]
                  toolsweights["personality"]=@weights["p_11_#{pt}"]
                else
                  toolsweights["scores"]=56.7888888888889
                end
              else #12 to 15 factors
                toolsweights["scores"]=50.0
                if tools.include?("chk_selectedtools_mylifematch")
                  toolsweights["goals"]=@weights["ga_15_#{g}"]
                  toolsweights["situation"]=@weights["s_15_#{cs}"]
                  toolsweights["activities"]=@weights["ga_15_#{fa}"]
                  toolsweights["personality"]=@weights["p_15_#{pt}"]
                else
                  toolsweights["scores"]=62.49875
                end
              end #end 12 to 15 factors
            end #end <=7
          end #end <=3                    
      else #only my scores are selected
        toolsweights["scores"]=100.0
      end      
    else #no my scores tool
      toolsweights["scores"]=0.0
      if tools.include?("chk_selectedtools_mylifematch")
          toolsweights["goals"]=@weights["ga_3_#{g}"]
          toolsweights["situation"]=@weights["s_3_#{cs}"]
          toolsweights["activities"]=@weights["ga_3_#{fa}"]
          toolsweights["personality"]=@weights["p_3_#{pt}"]
      end      
    end  
    toolsweights["lifematch"] = toolsweights["goals"]+toolsweights["situation"]+toolsweights["personality"]+toolsweights["activities"]    
    
    #always my points of view has the rest of the percentage
    if tools.include?("chk_selectedtools_mypointsofview")
      toolsweights["mypoints"]=100.0-(toolsweights["lifematch"]+toolsweights["scores"])
    else
      toolsweights["mypoints"]=0.0
      if tools.include?("chk_selectedtools_mylifematch") && tools.include?("chk_selectedtools_myscores")
         toolsweights["scores"]=toolsweights["scores"]+(toolsweights["scores"]/(toolsweights["scores"]+toolsweights["lifematch"]))*(100.0-(toolsweights["scores"]+toolsweights["lifematch"]))
         
         toolsweights["goals"]=toolsweights["goals"]/toolsweights["lifematch"]*(100.0-toolsweights["scores"])
         toolsweights["situation"]=toolsweights["situation"]/toolsweights["lifematch"]*(100.0-toolsweights["scores"])
         toolsweights["activities"]=toolsweights["activities"]/toolsweights["lifematch"]*(100.0-toolsweights["scores"])
         toolsweights["personality"]=toolsweights["personality"]/toolsweights["lifematch"]*(100.0-toolsweights["scores"])

         toolsweights["lifematch"] = toolsweights["goals"]+toolsweights["situation"]+toolsweights["personality"]+toolsweights["activities"]
      end
    end
    
    #only my life profile tool    
    if(toolsweights["mypoints"]==0.0 && toolsweights["scores"]==0.0)
      toolsweights["goals"]=@weights["ga_3_#{g}"]/toolsweights["lifematch"]*100.0
      toolsweights["situation"]=@weights["s_3_#{cs}"]/toolsweights["lifematch"]*100.0
      toolsweights["activities"]=@weights["ga_3_#{fa}"]/toolsweights["lifematch"]*100.0
      toolsweights["personality"]=@weights["p_3_#{pt}"]/toolsweights["lifematch"]*100.0
      toolsweights["lifematch"] = toolsweights["goals"]+toolsweights["situation"]+toolsweights["personality"]+toolsweights["activities"]
    end    
    
  end
  
  #contains the weights in a table 
  def self.weightsTable_lifematch(weights)
    #tool_factors_XX
    #ga: goals and activities
    #s: current situation
    #p: personality
    weights["ga_3_1"]=8.10074074074074
    weights["ga_3_2"]=8.10074074074074
    weights["ga_3_3"]=8.56425925925926
    weights["ga_3_4"]=8.56425925925926
    weights["ga_3_5"]=9.02777777777778
    weights["ga_3_6"]=9.02777777777778
    
    weights["ga_7_1"]=7.42567901234568
    weights["ga_7_2"]=7.42567901234568
    weights["ga_7_3"]=7.85057098765432
    weights["ga_7_4"]=7.85057098765432
    weights["ga_7_5"]=8.27546296296296
    weights["ga_7_6"]=8.27546296296296
    
    weights["ga_11_1"]=6.75061728395062
    weights["ga_11_2"]=6.75061728395062
    weights["ga_11_3"]=7.13688271604938
    weights["ga_11_4"]=7.13688271604938
    weights["ga_11_5"]=7.52314814814815
    weights["ga_11_6"]=7.52314814814815
    
    weights["ga_15_1"]=6.07555555555556
    weights["ga_15_2"]=6.07555555555556
    weights["ga_15_3"]=6.42319444444444
    weights["ga_15_4"]=6.42319444444444
    weights["ga_15_5"]=6.77083333333333
    weights["ga_15_6"]=6.77083333333333
    
    weights["s_3_1"]=8.10074074074074
    weights["s_3_2"]=8.56425925925926
    weights["s_3_3"]=9.02777777777778
    
    weights["s_7_1"]=7.42567901234568
    weights["s_7_2"]=7.85057098765432
    weights["s_7_3"]=8.27546296296296
    
    weights["s_11_1"]=6.75061728395062
    weights["s_11_2"]=7.13688271604938
    weights["s_11_3"]=7.52314814814815
    
    weights["s_15_1"]=6.07555555555556
    weights["s_15_2"]=6.42319444444444
    weights["s_15_3"]=6.77083333333333
    
    weights["p_3_1"]=9.02777777777778
    weights["p_7_1"]=8.27546296296296
    weights["p_11_1"]=7.52314814814815
    weights["p_15_1"]=6.77083333333333
    weights["p_3_0"]=weights["p_7_0"]=weights["p_11_0"]=weights["p_15_0"]=0.0
    
  end

  
  #retrieve decision type - checklist id
  def self.decisionChecklistId(decision)
    res = find_by_sql(["SELECT lsd_checklist_id FROM lsd_decisions WHERE id = #{decision} LIMIT 1"])
    res[0].lsd_checklist_id
  end
  
  #retrieve decision type - checklist id
  def self.decisionChecklistExternResources(decision)
    res = find_by_sql(["SELECT CL.grydz_script FROM lsd_decisions D, lsd_checklists CL WHERE D.id = #{decision} and CL.id=D.lsd_checklist_id LIMIT 1"])
    res.nil? ? nil : res[0]
  end
  
  #public decisions
  def self.publicDecisions(locale,decisiontypesearch, decisionnametypesearch)
    if(decisiontypesearch!="") 
      decisiontypesearch=" and D.lsd_checklist_id LIKE '#{decisiontypesearch}'"
    end

    if(decisionnametypesearch!="")
      decisiontypesearch=" and D.d_name LIKE '#{decisionnametypesearch}'"
    end
    #2010-06-28 changed to any language
    #find_by_sql("SELECT D.id, D.d_name, D.d_outcome, D.d_publisheddate, D.lsd_checklist_id, D.d_language, UP.up_publicname, A.da_name FROM lsd_decisions D, lsd_userprofiles UP, lsd_decisionalternatives A  WHERE D.d_public=1 #{decisiontypesearch} and D.d_language LIKE '#{locale}' and D.lsd_users_id = UP.id and D.d_bestoption = A.id ORDER BY d_publisheddate DESC")
    find_by_sql("SELECT D.id, D.d_name, D.d_outcome, D.d_publisheddate, D.lsd_checklist_id, D.d_language, UP.up_publicname, A.da_name FROM lsd_decisions D, lsd_userprofiles UP, lsd_decisionalternatives A  WHERE D.d_public=1 #{decisiontypesearch} and D.lsd_users_id = UP.id and D.d_bestoption = A.id ORDER BY D.d_publisheddate DESC")
  end#end method
  
  def self.publicDecisions_homepage(locale)
    #2010-06-28 changed to any language
    #find_by_sql("SELECT D.id, D.d_name, D.d_publisheddate, D.lsd_checklist_id, D.d_language, UP.up_publicname, A.da_name FROM lsd_decisions D, lsd_userprofiles UP, lsd_decisionalternatives A  WHERE D.d_public=1 and D.d_language LIKE '#{locale}' and D.lsd_users_id = UP.id and D.d_bestoption = A.id ORDER BY d_publisheddate DESC LIMIT 15")
    find_by_sql("SELECT D.id, D.d_name, D.d_publisheddate, D.lsd_checklist_id, D.d_language, UP.up_publicname, A.da_name FROM lsd_decisions D, lsd_userprofiles UP, lsd_decisionalternatives A  WHERE D.d_public=1 and D.lsd_users_id = UP.id and D.d_bestoption = A.id ORDER BY D.d_publisheddate DESC LIMIT 15")
  end

  def self.countbydecision_checklist(decision_name)
    name_en = decision_name[0].english
    name_es = decision_name[0].spanish
    find_by_sql("SELECT Count(lsd_decisions.d_name) AS total, lsd_decisions.d_name FROM lsd_decisions WHERE lsd_decisions.d_name LIKE  \"#{name_en}\" OR lsd_decisions.d_name LIKE  \"#{name_es}\" GROUP BY lsd_decisions.d_name")
  end

  def self.countbydecision(decision_name)
    find_by_sql("SELECT Count(lsd_decisions.d_name) AS total, lsd_decisions.d_name FROM lsd_decisions WHERE lsd_decisions.d_name LIKE  \"#{decision_name}\" GROUP BY lsd_decisions.d_name")
  end
  
  #get used checklists
  def self.decisionDecitionTypes(locale)
    find_by_sql(["SELECT distinct d_name as d_name, lsd_checklist_id FROM lsd_decisions WHERE d_public=1 and d_bestoption_tie='foo' and d_language LIKE '#{locale}' and lsd_checklist_id != 0 GROUP BY LOWER(d_name) ORDER BY LOWER(d_name)"])
  end
  
  #get decision information for action plan template
  def self.getForActionPlan(decision)
   temp = find_by_sql(["SELECT D.d_name, D.d_objective, D.d_creationdate, D.d_bestoption FROM lsd_decisions D WHERE D.id=#{decision} LIMIT 1"])         
   if temp[0].d_bestoption == -1 #there is a tie
      temp[0]      
   else
      temp2 = find_by_sql(["SELECT A.da_name FROM lsd_decisionalternatives A WHERE A.id=#{temp[0].d_bestoption} LIMIT 1"])      
      temp[0][:da_name] = temp2[0].da_name
      temp[0]
   end    
      
  end
  
  #decision has action plan
  def self.updateActionPlan(decision)
    update_all('d_actionplan = 1', 'id='+decision.to_s)
  end
  
  #flag=1 : summary is blocked, the user need to complete the score factors
  #flag=0 : summary is un-blocked
  def self.updateFactorFlag(decision, flag)
    update_all("d_factorflag = #{flag}", "id=#{decision}")
  end

  def self.mostselectedchecklists(locale)
    #Count(lsd_decisions.lsd_checklist_id) AS total, 
    #total
    find_by_sql("SELECT DISTINCT lsd_decisions.lsd_checklist_id AS id, lsd_decisions.d_name AS name, d_completedate
                 FROM lsd_decisions
                 WHERE lsd_decisions.lsd_checklist_id <> '0' AND
                 lsd_decisions.d_language = '#{locale}'  
                 ORDER BY d_completedate DESC
                 LIMIT 10")
                  
  end

  def self.total_decisions_homepage
    find_by_sql("SELECT Count(lsd_decisions.id) AS total FROM lsd_decisions")[0]
  end

  #actualizaciones para webservices, jucachap
  def self.add_tool_off(decision)
    update_all("`d_selectedtools` = 'chk_selectedtools_myscores', `d_selectedtools_text` = 'chk_selectedtools_myscores', `d_seccioncreated` = '1;1;1;0;0;0;0;0;0;0;0;0;0;;;;'", "id=#{decision}")
    #update_all("d_seccioncomeback = 'lsd_decisionalternatives'", "id=#{decision}")
  end

  def self.update_seccion_and_comeback_off(seccion, comeback, decision)
    update_all("d_seccioncreated = '#{seccion}', d_seccioncomeback = '#{comeback}'", "id=#{decision}")
    #1;1;1;0;0;0;0;0;0;0;0;0;0;0;0;;
  end
  #end jucachap

  #jucachap february 4, 2010. All decisions made by iphone (webservices)
  def self.get_decisions_by_iphone
    find(:all, :conditions => "d_iphone = 1")
  end

  def self.get_checklisttranslation_by_id(id)
    find_by_sql("SELECT `es-MX` as `spanish`, `en-US` as `english` FROM lsd_checklisttranslations WHERE lsd_checklisttranslations.id = #{id}")
  end

end


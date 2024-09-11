class LsdSimonclarity < ActiveRecord::Base
  #get all tips
  def self.getArticle(week, lang)
    res = LsdSimonclarity.find_by_sql("SELECT sc_article_name, sc_article_txt FROM lsd_simonclarities WHERE (sc_week = #{week} or default_clarity=1) and lang LIKE '#{lang}' ORDER BY default_clarity DESC LIMIT 2")
    if res.size == 2
      res[1]
    else
      res[0]
    end
  end
end

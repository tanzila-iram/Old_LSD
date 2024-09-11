# Methods added to this helper will be available to all templates in the application.
module ApplicationHelper
  # options
  # :start_date, sets the time to measure against, defaults to now
  # :date_format, used with <tt>to_formatted_s<tt>, default to :default
  def timeago(time, options = {})
    start_date = options.delete(:start_date) || Time.new
    date_format = options.delete(:date_format) || :default
    delta_minutes = (start_date.to_i - time.to_i).floor / 60

    if delta_minutes.abs <= (8724*60) # eight weeks… I’m lazy to count days for longer than that
      distance = distance_of_time_in_words(delta_minutes);
      if delta_minutes < 0
        "#{distance} #{t 'pages.Public_Decisions.txt_timeago_from_now'}"
      else
        "#{distance} #{t 'pages.Public_Decisions.txt_timeago_ago'}"
      end
    else
      #"#{t 'pages.Public_Decisions.txt_timeago_on'} #{system_date.to_formatted_s(date_format)}"
      "#{t 'pages.Public_Decisions.txt_timeago_on'} #{time.to_s(:db).split(" ")[0]}"
    end
  end

  def distance_of_time_in_words(minutes)
    case
      when minutes < 1
        "#{t 'pages.Public_Decisions.txt_timeago_less_than_minute'}"
      when minutes < 50
        pluralize(minutes, "minute")
      when minutes < 90
        "#{t 'pages.Public_Decisions.txt_timeago_about_one_hour'}"
      when minutes < 1080
        "#{(minutes / 60).round} #{t 'pages.Public_Decisions.txt_timeago_hours'}"
      when minutes < 1440
        "#{t 'pages.Public_Decisions.txt_timeago_one_day'}"
      when minutes < 2880
        "#{t 'pages.Public_Decisions.txt_timeago_about_one_day'}"
      else
        "#{(minutes / 1440).round} #{t 'pages.Public_Decisions.txt_timeago_days'}"
    end
  end

end

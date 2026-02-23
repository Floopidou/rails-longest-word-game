require "open-uri"
require "json"

class GamesController < ApplicationController
  def new
    @letters = generate_grid(10)
  end

  def score
    raise unless params[:word]
    @word = params[:word]
    @lettercase = params[:letters]
    @sentence = "..."
    # check if in grid
    if subarray?(@word.upcase.chars, @lettercase.chars)
      # api call
      api_url = "https://dictionary.lewagon.com/#{@word}"
      serialized = URI.parse(api_url).read
      parsed = JSON.parse(serialized)
      if parsed["found"]
        if session[:score]
          session[:score] += @word.size
        else
          session[:score] = @word.size
        end
        @sentence = "Congrats! #{@word} is valid, your score is #{session[:score]}"
      else
        @sentence = "Sorry, but #{@word} is not an english word"
      end
    else
      @sentence = "Sorry, but #{@word} can't be built out of #{@lettercase}"
    end
  end

  def generate_grid(grid_size)
    grid = []
    alphabet = ("A".."Z").to_a
    grid_size.times { grid << alphabet.sample }
    grid
  end

  def subarray?(array, grid)
    array.all? do |x|
      grid.include?(x) && array.count(x) <= grid.count(x)
    end
  end
end

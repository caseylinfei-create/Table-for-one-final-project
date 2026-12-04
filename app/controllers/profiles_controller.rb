class ProfilesController < ApplicationController
  def show
    render({ :template => "profile_templates/show" })
  end

  def update
    current_user.name = params.fetch("name_param", current_user.name)
    current_user.chef = params.fetch("chef_param", current_user.chef)

    if current_user.save
      redirect_to("/profile", { :notice => "Profile saved." })
    else
      redirect_to("/profile", { :alert => current_user.errors.full_messages.to_sentence })
    end
  end
end

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

ActionMailer::Base.perform_deliveries = false
puts "Cleaning database..."
User.destroy_all

user_count = rand(75..100)
print "Creating #{user_count} users... (0/#{user_count})"
users_serialized = []
hashed_password = Devise::Encryptor.digest(User, "password")
user_count.times do |i|
  users_serialized << {
    email: Faker::Internet.unique.email,
    encrypted_password: hashed_password,
    username: Faker::Name.unique.name,
    created_at: Time.current,
    updated_at: Time.current
  }
  print "\rCreating #{user_count} users... (#{i+1}/#{user_count})"
end
User.insert_all(users_serialized)
users = User.all.to_a

print "\nGenerating user content... (0/#{user_count})"
all_lists_serialized = []
all_posts_serialized = []
users.each_with_index do |user, i|
  user_list_names = Set.new
  all_lists_serialized << {
    user_id: user.id,
    title: "Created Lists",
    created_at: Time.current,
    updated_at: Time.current
  }
  all_lists_serialized << {
    user_id: user.id,
    title: "Created Posts",
    created_at: Time.current,
    updated_at: Time.current
  }
  all_lists_serialized << {
    user_id: user.id,
    title: "Liked Elements",
    created_at: Time.current,
    updated_at: Time.current
  }
  user_list_names << "Created Lists"
  user_list_names << "Created Posts"
  user_list_names << "Liked Elements"
  num_lists = rand(0..50)
  num_lists.times do
    title = Faker::Book.title
    while user_list_names.include?(title)
      title = Faker::Book.title
    end
    user_list_names << title
    all_lists_serialized << {
      user_id: user.id,
      title: title,
      created_at: Time.current,
      updated_at: Time.current
    }
  end
  rand(0..30).times do
    all_posts_serialized << {
      author_id: user.id,
      title: Faker::Lorem.sentence(word_count: 4),
      content: Faker::Lorem.paragraphs(number: 3).join("\n\n"),
      created_at: Time.current,
      updated_at: Time.current
    }
  end
  print "\rGenerating user content... (#{i+1}/#{user_count})"
end
List.insert_all(all_lists_serialized)
all_lists = List.includes(:user).all.to_a
Post.insert_all(all_posts_serialized)
all_posts = Post.includes(:author).all.to_a

print("\nPopulating #{all_lists.size} lists... (0/#{all_lists.size})")
all_lists_children_serialized = []
all_lists.each_with_index do |list, i|
  if [ "Created Lists", "Created Posts", "Liked Elements" ].include?(list.title)
      next
  end
  all_lists_children_serialized << {
    parent_id: list.user.created_lists.id,
    element_type: "List",
    element_id: list.id,
    created_at: Time.current,
    updated_at: Time.current
  }
  all_lists.sample(rand(0..20)).each do |slist|
    if [ "Created Lists", "Created Posts", "Liked Elements" ].include?(slist.title)
      next
    end
    all_lists_children_serialized << {
      parent_id: list.id,
      element_type: "List",
      element_id: slist.id,
      created_at: Time.current,
      updated_at: Time.current
    }
  end
  all_posts.sample(rand(0..30)).each do |spost|
    all_lists_children_serialized << {
      parent_id: list.id,
      element_type: "Post",
      element_id: spost.id,
      created_at: Time.current,
      updated_at: Time.current
    }
  end
  print("\rPopulating #{all_lists.size} lists... (#{i+1}/#{all_lists.size})")
end
ListElement.insert_all(all_lists_children_serialized)

print("\nPopulating #{all_posts.size} posts... (0/#{all_posts.size})")
all_posts_root_serialized = []
all_comments_serialized = []
all_posts.each_with_index do |post, i|
  all_posts_root_serialized << {
      parent_id: post.author.created_posts.id,
      element_type: "Post",
      element_id: post.id,
      created_at: Time.current,
      updated_at: Time.current
    }
  rand(0..100).times do
    all_comments_serialized << {
      post_id: post.id,
      user_id: users.sample.id,
      content: Faker::Lorem.sentence,
      created_at: Time.current,
      updated_at: Time.current
    }
  end
  print("\rPopulating #{all_posts.size} posts... (#{i+1}/#{all_posts.size})")
end
PostComment.insert_all(all_comments_serialized)
ListElement.insert_all(all_posts_root_serialized)

print("\nLiking content... (0/#{users.size})")
users.each_with_index do |user, i|
  user.liked_users << users.sample(rand(0..20))
  user.liked_lists << all_lists.sample(rand(0..20))
  user.liked_posts << all_posts.sample(rand(0..20))
  user.liked_comments << PostComment.order("RANDOM()").limit(rand(0..20))
  print("\rLiking content... (#{i+1}/#{users.size})")
end

puts "\nFinished creating and populating #{User.count} users, #{List.count} lists, #{Post.count} posts, and #{PostComment.count} comments with a combined total of #{Like.count} likes."
ActionMailer::Base.perform_deliveries = true

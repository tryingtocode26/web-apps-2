require "test_helper"

class CompaniesTest < ActionDispatch::IntegrationTest
  test "index displays company names and details links" do
    # Create test data
    Company.create(name: "Google")
    Company.create(name: "Apple")

    # Visit the companies index page
    get "/companies"

    # Verify the response is successful
    assert_response :success

    # Verify company names and details links appear on the page
    assert_select "li" do |li_elements|
      li_elements.each do |li|
        assert_select li, "a", text: "Details"
      end
    end
    assert_select "li", text: /Google/
    assert_select "li", text: /Apple/
  end

  test "show displays company details and contacts" do
    # Create a company and associated contact
    company = Company.create(name: "Google", city: "Mountain View", state: "CA")
    Contact.create(first_name: "Sundar", last_name: "Pichai", company_id: company["id"])

    # Visit the company show page
    get "/companies/#{company["id"]}"

    # Verify the response is successful
    assert_response :success

    # Verify company details appear on the page
    assert_select "h1", text: "Google"
    assert_select "h2", text: "Mountain View, CA"

    # Verify contact appears on the page
    assert_select "li", text: /Sundar Pichai/
  end

  test "new displays the new company form" do
    # Visit the new company page
    get "/companies/new"

    # Verify the response is successful
    assert_response :success

    # Verify form fields are present, matching form_with generated names
    assert_select "form"
    assert_select "input[name='company[name]']"
    assert_select "input[name='company[city]']"
    assert_select "input[name='company[state]']"
    assert_select "input[name='company[url]']"
  end

  test "create adds a new company and redirects to show with notice" do
    assert_difference("Company.count") do
      post "/companies", params: { company: { name: "Tesla", city: "Austin", state: "TX", url: "https://tesla.com" } }
    end
    assert_redirected_to company_path(Company.last)
    follow_redirect!
    assert_response :success
    assert_equal "Company Created", flash[:notice]
    assert_select "h1", text: "Tesla"
    assert_select "h2", text: "Austin, TX"
    assert_select "a[href='https://tesla.com']", text: "https://tesla.com"
  end

  test "edit displays the edit company form with existing data" do
    # Create a company
    company = Company.create(name: "Google", city: "Mountain View", state: "CA", url: "https://google.com")

    # Visit the edit page
    get "/companies/#{company["id"]}/edit"

    # Verify the response is successful
    assert_response :success

    # Verify form is pre-filled with existing data
    assert_select "input[name='company[name]'][value='Google']"
    assert_select "input[name='company[city]'][value='Mountain View']"
    assert_select "input[name='company[state]'][value='CA']"
    assert_select "input[name='company[url]'][value='https://google.com']"
  end

  test "update modifies a company and redirects to index" do
    # Create a company
    company = Company.create(name: "Google", city: "Mountain View", state: "CA")

    # Submit the edit form with updated data
    patch "/companies/#{company["id"]}", params: { name: "Alphabet", city: "Mountain View", state: "CA" }

    # Verify redirect to companies index
    assert_response :redirect
    follow_redirect!
    assert_response :success

    # Verify the updated name appears on the index page
    assert_select "li", text: "Alphabet"

    # Verify the company was updated in the database
    company.reload
    assert_equal "Alphabet", company["name"]
  end

  test "destroy deletes a company and redirects to index" do
    # Create a company
    company = Company.create(name: "Google", city: "Mountain View", state: "CA")

    # Verify the company exists
    assert_equal 1, Company.count

    # Submit the delete request
    delete "/companies/#{company["id"]}"

    # Verify redirect to companies index
    assert_response :redirect
    follow_redirect!
    assert_response :success

    # Verify the company was removed from the database
    assert_equal 0, Company.count
  end

  test "create fails to add a new company with alert and renders new" do
    assert_no_difference("Company.count") do
      post "/companies", params: { company: { name: "", city: "Austin", state: "TX", url: "https://tesla.com" } }
    end
    assert_response :unprocessable_entity
    assert_equal "Company Not Created", flash[:alert]
    assert_select "form" # Ensure the new form is rendered
  end
end

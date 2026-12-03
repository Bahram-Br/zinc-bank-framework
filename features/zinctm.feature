@zinctm
Feature: zincTM login and dashboard

    # Quarantined: ZincTM login now shows a captcha, automation cannot pass it
    @smoke @positive @quarantined
    Scenario: Login successfully and show the dashboard
        Given I am on the login zincTM page
        When I am logging with valid credentials
        Then I should see zincTM dashboard

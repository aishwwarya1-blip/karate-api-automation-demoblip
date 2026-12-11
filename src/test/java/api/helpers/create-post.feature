@ignore
Feature: Helper - create a post (called from other features)

  Scenario:
    Given url baseUrl
    And path 'posts'
    And request { title: '#(title)', body: '#(body)', userId: '#(userId)' }
    When method post
    Then status 201
    * def id = response.id

Feature: End-to-end flow with a reusable helper feature

  Background:
    * url baseUrl

  Scenario: Create a post through a helper, then read comments for another post
    # reusable call - the helper lives in helpers/create-post.feature
    * def created = call read('classpath:api/helpers/create-post.feature') { title: 'karate e2e', body: 'created by helper', userId: 1 }
    * match created.response.title == 'karate e2e'
    * match created.id == '#number'

    Given path 'posts', 1, 'comments'
    When method get
    Then status 200
    And match each response contains { postId: 1, id: '#number', email: '#string' }

  Scenario: Comments can be queried by postId
    Given path 'comments'
    And param postId = 2
    When method get
    Then status 200
    And match response == '#[5]'
    And match each response[*].postId == 2

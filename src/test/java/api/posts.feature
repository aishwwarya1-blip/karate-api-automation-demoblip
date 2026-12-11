Feature: Posts API - CRUD, schema validation and filtering

  Background:
    * url baseUrl
    * def postSchema = { id: '#number', userId: '#number', title: '#string', body: '#string' }

  @smoke
  Scenario: Get a single post and validate its schema
    Given path 'posts', 1
    When method get
    Then status 200
    And match response == postSchema
    And match response.id == 1
    And assert responseTime < 3000

  @smoke
  Scenario: List all posts and validate every item
    Given path 'posts'
    When method get
    Then status 200
    And match response == '#[100]'
    And match each response == postSchema

  Scenario: Filter posts by userId using query params
    Given path 'posts'
    And param userId = 3
    When method get
    Then status 200
    And match response == '#[10]'
    And match each response contains { userId: 3 }

  @smoke
  Scenario: Create a post from a JSON test data file
    * def payload = read('classpath:api/data/new-post.json')
    Given path 'posts'
    And request payload
    When method post
    Then status 201
    And match response contains { title: '#(payload.title)', body: '#(payload.body)', userId: '#(payload.userId)' }
    And match response.id == '#number'

  Scenario: Update a post with PUT
    Given path 'posts', 1
    And request { id: 1, title: 'updated title', body: 'updated body', userId: 1 }
    When method put
    Then status 200
    And match response.title == 'updated title'

  Scenario: Partially update a post with PATCH
    Given path 'posts', 1
    And request { title: 'patched title' }
    When method patch
    Then status 200
    And match response.title == 'patched title'

  Scenario: Delete a post
    Given path 'posts', 1
    When method delete
    Then status 200

  Scenario: Requesting a post that does not exist returns 404
    Given path 'posts', 99999
    When method get
    Then status 404

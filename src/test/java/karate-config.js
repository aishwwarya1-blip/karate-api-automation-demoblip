function fn() {
  var env = karate.env || 'dev';
  karate.log('karate.env =', env);

  var config = {
    env: env,
    baseUrl: 'https://jsonplaceholder.typicode.com'
  };

  // point other environments at their own base URLs
  if (env == 'qa') {
    config.baseUrl = 'https://jsonplaceholder.typicode.com';
  }

  karate.configure('connectTimeout', 5000);
  karate.configure('readTimeout', 10000);
  return config;
}

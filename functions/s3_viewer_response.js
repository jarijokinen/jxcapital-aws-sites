function handler(event) {
  var h = event.request.headers;
  var res = event.response;

  res.cookies['cf_country'] = {
    value: (h['cloudfront-viewer-country'] ? h['cloudfront-viewer-country'].value : 'ZZ'),
    attributes: 'Path=/; Max-Age=2592000; SameSite=Lax; Secure'
  };

  return res;
}

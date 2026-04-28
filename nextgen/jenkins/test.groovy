import groovy.json.JsonSlurper

List<String> resultArray = new ArrayList<String>()

def get_rows
try {
    get_rows = { url ->
        HttpURLConnection connection = new URL(url).openConnection()
        connection.setRequestProperty("Accept", "application/vnd.api+json");
        connection.connect()
        if (connection.responseCode == 200) {
            jsonSlurper = new JsonSlurper()
            // get the JSON response
            inStream = connection.inputStream
            response = jsonSlurper.parse(inStream)
            links = response.links
            services = response.data
            services
            services.each { service -> resultArray.add(service.id) }
            if ('next' in links) {
                get_rows.trampoline(links['next'])
            }
        } else {
            print connection.responseCode + ": " + connection.inputStream.text
        }
    }
} catch (e) {
    print(e)
}
get_rows = get_rows.trampoline()
get_rows(QAIRON_ENDPOINT + '/api/rest/v1/service?page[size]=50')
println resultArray


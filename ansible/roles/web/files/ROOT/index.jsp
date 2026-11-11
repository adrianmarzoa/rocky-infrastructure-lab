<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<head>
    <title>Rocky Infrastructure Lab</title>
</head>
<body>
    <h1>Rocky Infrastructure Lab</h1>
    <p>App served by Apache and Tomcat.</p>
    <p>Server: <%= request.getServerName() %></p>
    <p>Time: <%= new java.util.Date() %></p>
</body>
</html>
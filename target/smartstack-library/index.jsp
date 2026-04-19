<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Root page — redirect to login (or dashboard if logged in)
    response.sendRedirect(request.getContextPath() + "/login");
%>

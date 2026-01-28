<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.Enumeration" %>
<%

  Enumeration<String> parameterNames = request.getParameterNames();
  %><h1>Dummy display</h1>
    <table border="1">
      <thead>
        <tr>
          <th>Attribute Name</th>
          <th>Attribute Value</th>
        </tr>
      </thead>
      <tbody>
        <% while (parameterNames.hasMoreElements()) { 
          String paramName = parameterNames.nextElement();
          String paramValue = request.getParameter(paramName);
          // Process parameter
          System.out.println("key : " + paramName + "\t\t,value: " + paramValue);%>
          <tr>
            <td><%= paramName %></td>
            <td><%= paramValue %></td>
          </tr>
        <% } %>
      </tbody>
    </table>
<%%>


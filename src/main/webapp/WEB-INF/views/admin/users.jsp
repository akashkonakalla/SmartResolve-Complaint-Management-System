<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.smartresolve.model.User" %>
<%!
    private static String escapeHtml(String value) {
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<%
    @SuppressWarnings("unchecked")
    List<User> users = (List<User>) request.getAttribute("users");
    String adminName = (String) session.getAttribute("userName");
    String successMessage = (String) request.getAttribute("successMessage");
    String errorMessage = (String) request.getAttribute("errorMessage");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Users &amp; Technicians — SmartResolve Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body { background-color: #f4f6f9; }
        .card-panel {
            border: none;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.05);
        }
    </style>
</head>
<body>

    <nav class="navbar navbar-expand-lg navbar-dark bg-dark sticky-top shadow-sm">
        <div class="container-fluid px-4">
            <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/admin/dashboard">
                <i class="bi bi-shield-lock text-primary me-2"></i>SmartResolve <span class="badge bg-danger ms-1 small">Admin</span>
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#adminNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="adminNav">
                <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard">
                            <i class="bi bi-speedometer2 me-1"></i>Dashboard
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/complaints">
                            <i class="bi bi-card-checklist me-1"></i>All Complaints
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active fw-semibold" href="${pageContext.request.contextPath}/admin/users">
                            <i class="bi bi-people me-1"></i>Users &amp; Technicians
                        </a>
                    </li>
                </ul>
                <div class="d-flex align-items-center">
                    <span class="text-white-50 small me-3">
                        <i class="bi bi-person-fill-gear me-1"></i><%= escapeHtml(adminName != null ? adminName : "Admin") %>
                    </span>
                    <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">
                        <i class="bi bi-box-arrow-right me-1"></i>Logout
                    </a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container-fluid px-4 py-4">

        <div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
            <div>
                <h3 class="fw-bold mb-1">Users &amp; Technicians</h3>
                <p class="text-muted small mb-0">Register new maintenance technicians or manage user roles</p>
            </div>
            <button type="button" class="btn btn-primary fw-semibold" data-bs-toggle="modal" data-bs-target="#addTechnicianModal">
                <i class="bi bi-person-plus-fill me-1"></i>Add Technician / Staff
            </button>
        </div>

        <% if (successMessage != null) { %>
            <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i><%= escapeHtml(successMessage) %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <% if (errorMessage != null) { %>
            <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i><%= escapeHtml(errorMessage) %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <div class="card card-panel bg-white overflow-hidden">
            <% if (users == null || users.isEmpty()) { %>
                <div class="text-center py-5">
                    <i class="bi bi-people fs-1 text-muted"></i>
                    <h5 class="mt-3 text-secondary">No users found</h5>
                </div>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th class="ps-4">ID</th>
                                <th>Full Name</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>Role</th>
                                <th>Joined</th>
                                <th class="text-end pe-4">Change Role</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (User u : users) { %>
                                <tr>
                                    <td class="ps-4 text-muted fw-semibold">#<%= u.getId() %></td>
                                    <td class="fw-semibold"><%= escapeHtml(u.getFullName()) %></td>
                                    <td><%= escapeHtml(u.getEmail()) %></td>
                                    <td><%= escapeHtml(u.getPhone() != null && !u.getPhone().isEmpty() ? u.getPhone() : "-") %></td>
                                    <td>
                                        <% if (u.isAdmin()) { %>
                                            <span class="badge bg-danger">ADMIN</span>
                                        <% } else if (u.isTechnician()) { %>
                                            <span class="badge bg-primary">TECHNICIAN</span>
                                        <% } else { %>
                                            <span class="badge bg-secondary">USER</span>
                                        <% } %>
                                    </td>
                                    <td class="small text-muted"><%= u.getCreatedAt() %></td>
                                    <td class="text-end pe-4">
                                        <form action="${pageContext.request.contextPath}/admin/users/role" method="POST" class="d-inline-flex align-items-center gap-2">
                                            <input type="hidden" name="csrfToken" value="${csrfToken}">
                                            <input type="hidden" name="userId" value="<%= u.getId() %>">
                                            <select name="role" class="form-select form-select-sm" style="width: auto;">
                                                <option value="USER" <%= u.isUser() ? "selected" : "" %>>USER</option>
                                                <option value="TECHNICIAN" <%= u.isTechnician() ? "selected" : "" %>>TECHNICIAN</option>
                                                <option value="ADMIN" <%= u.isAdmin() ? "selected" : "" %>>ADMIN</option>
                                            </select>
                                            <button type="submit" class="btn btn-outline-primary btn-sm">Update</button>
                                        </form>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </div>

    <!-- Add Technician / Staff Modal -->
    <div class="modal fade" id="addTechnicianModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/users/create" method="POST">
                    <input type="hidden" name="csrfToken" value="${csrfToken}">
                    <div class="modal-header">
                        <h5 class="modal-title fw-bold">
                            <i class="bi bi-person-plus-fill text-primary me-2"></i>Register New Technician / User
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label fw-semibold">Full Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" name="fullName" placeholder="e.g. Vikram Rao (HVAC)" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold">Email Address <span class="text-danger">*</span></label>
                            <input type="email" class="form-control" name="email" placeholder="e.g. tech3@smartresolve.com" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold">Phone Number</label>
                            <input type="text" class="form-control" name="phone" placeholder="e.g. 9876543215">
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold">Temporary Password <span class="text-danger">*</span></label>
                            <input type="password" class="form-control" name="password" minlength="6" placeholder="Minimum 6 characters" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold">Account Role <span class="text-danger">*</span></label>
                            <select class="form-select" name="role" required>
                                <option value="TECHNICIAN" selected>TECHNICIAN</option>
                                <option value="USER">USER</option>
                                <option value="ADMIN">ADMIN</option>
                            </select>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary btn-sm fw-semibold">
                            <i class="bi bi-check-lg me-1"></i>Create Account
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>

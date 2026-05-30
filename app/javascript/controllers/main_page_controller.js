import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="main-page"
export default class extends Controller {
  connect() {
    document.addEventListener("click", (e) => {
      if (!(this.createListFormTarget.parentNode.contains(e.target) || this.treePickerTarget.contains(e.target) || !this.treePickerTarget.classList.contains("hidden"))) {
        this.createListFormTarget.classList.add("hidden");
      }
      if (!this.profileFormTarget.parentNode.contains(e.target)) {
        this.profileFormTarget.classList.add("hidden");
      }
    });
  }

  static targets = ["query", "title", "createListForm", "listTitle", "parentLocation", "errorLabel", "profileForm", "likedContent", "recentContent", "treePicker", "treeContainer", "parentLocation", "selectedParentName", "postForm", "postTitle", "postText", "postComment"];

  filter_content_by_text(e) {
    e.preventDefault();
    window.scrollTo({ top: 0, behavior: 'smooth' });
    this.element.querySelector('form').requestSubmit();
    // const search_text = this.queryTarget.value.toLowerCase().trim();
    // const search_words = search_text.split(/\s+/);

    // if (search_text === "") {
    //   this.titleTargets.forEach(item => {
    //     item.parentNode.style.display = "block";
    //     item.parentNode.style.order = 0;
    //   });
    //   return;
    // }
    // this.titleTargets.forEach(title => {
    //   const title_text = title.textContent.toLowerCase();
    //   const score = this.calculate_score(title_text, search_words, search_text);
    //   if (score > 0) {
    //     title.parentNode.style.display = "block";
    //     title.parentNode.style.order = -score;
    //   }
    //   else {
    //     title.parentNode.style.display = "none";
    //   }
    // });
  }

  show_create_list_form(e) {
    e.preventDefault();
    this.profileFormTarget.classList.add("hidden");
    this.createListFormTarget.classList.toggle("hidden");
    if (!this.createListFormTarget.classList.contains("hidden")) {
      this.listTitleTarget.focus();
    }
  }
  show_profile_form(e) {
    e.preventDefault();
    this.createListFormTarget.classList.add("hidden");
    this.profileFormTarget.classList.toggle("hidden");
  }
  redirect_to_content(e) {
    const url = e.currentTarget.dataset.url;
    if (url) {
      window.location.href = url;
    }
    else {
      console.log("Invalid URL for redirection");
    }
  }
  show_recent_content(e) {
    e.preventDefault();
    this.likedContentTarget.style.display = "none";
    this.recentContentTarget.style.display = "flex";
  }
  show_liked_content(e) {
    e.preventDefault();
    this.recentContentTarget.style.display = "none";
    this.likedContentTarget.style.display = "flex";
  }
  submit_new_list() {
    if (this.validate_title()) {
      const title = this.listTitleTarget.value;
      const parent_id = this.parentLocationTarget.value;
      const csrfToken = document.querySelector('meta[name="csrf-token"]').getAttribute("content");

      fetch("/lists", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": csrfToken
        },
        body: JSON.stringify({
          list: {parent_id: parent_id, title: title}
        })
      }).then(res => {
        if (res.ok) {
          return res.json()
        }
        else {
          throw new Error("Failed to create list");
        }
      }).then(data => {
        window.location.href = data.url
      }).catch(err => {
        console.error(err);
        alert("Something went wrong while creating the list");
      });
    }
  }

  calculate_score(text, search_words, search_text) {
    let score = 0;
    if (text.includes(search_text)) {
      score += 100;
    }

    for (let i = 0; i < search_words.length - 1; i++) {
      if (text.includes(`${search_words[i]} ${search_words[i+1]}`)) {
        score += 10;
      }
    }

    search_words.forEach(word => {
      if (text.includes(word)) {
        score += 1;
      }
    });

    return score;
  }

  validate_title() {
    const regex = /^[a-zA-Z0-9_\s().]+$/
    const isValid = regex.test(this.listTitleTarget.value);
    if (isValid || this.listTitleTarget.value === "") {
      this.errorLabelTarget.style.display = "none";
      return true;
    }
    else {
      const invalidRegex = /[a-zA-Z0-9_\s().]/g;
      const invalidChars = [...new Set(this.listTitleTarget.value.match(invalidRegex))];
      this.errorLabelTarget.style.display = "block";
      this.errorLabelTarget.innerText += ` (${invalidChars.join(", ")})`;
      return false;
    }
  }

  open_tree_picker() {
    this.treePickerTarget.classList.toggle("hidden");
    document.querySelector("#fade-out").classList.toggle("hidden");
    this.render_tree();
  }

  async render_tree() {
    const params = new URLSearchParams(window.location.search);
    const currentListId = params.get("id");
    const createdListsId = document.querySelector(".created_lists_node").getAttribute("data-id");
    const isListPage = window.location.pathname.includes("users/list") && currentListId;
    const url = isListPage ? `/lists/${currentListId}/hierarchy` : `/lists/${createdListsId}/hierarchy`
    const response = await fetch(url);
    const data = await response.json();

    this.treeContainerTarget.innerHTML = this.buildTreeHTML(data);
  }

  buildTreeHTML(data) {
    return `
      <div class="tree-node current highlighted" data-action="click->main-page#pick" data-id="${data.current.id}" data-name="${data.current.title}">
        ● ${data.current.title }
      </div>
      <div class="children-list">
        ${data.children.map(child => {
          return `
          <div class="tree-node child" data-action="click->main-page#pick" data-id="${child.id}" data-name="${child.title}">
            └ ${child.title}
          </div>
          `
        }).join('')}
      </div>
    `
  }

  pick(event) {
    const { id, name } = event.currentTarget.dataset;
    document.querySelectorAll(".tree-node").forEach(el => {
      el.classList.remove('highlighted');
    })
    event.currentTarget.classList.add('highlighted');

    this.parentLocationTarget.value = id
    this.selectedParentNameTarget.textContent = name
  }

  close_tree_picker() {
    document.querySelector("#fade-out").classList.toggle("hidden");
    this.treePickerTarget.classList.toggle("hidden");
  }

  show_post_form() {
    this.postFormTarget.classList.toggle("hidden");
    document.querySelector("#fade-out").classList.toggle("hidden");
  }

  submit_post(e) {
    e.preventDefault();
    if (!this.postTitleTarget.value) {
      this.postFormTarget.querySelector(".warning").classList.remove("hidden");
      return
    }
    const title = this.postTitleTarget.value;
    const text = this.postTextTarget.value;
    const listId = this.postFormTarget.dataset.listId;
    const csrfToken = document.querySelector('meta[name="csrf-token"]').getAttribute("content");

    fetch("/posts", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": csrfToken
      },
      body: JSON.stringify({
        post: {text: text, title: title, list_id: listId}
      })
    }).then(res => {
      if (res.ok) {
        this.close_post_form();
        return
      }
      else {
        throw new Error("Failed to create post");
      }
    }).catch(err => {
      console.error(err);
      alert("Something went wrong while creating the post");
    });
  }

  close_post_form() {
    this.postFormTarget.classList.toggle("hidden");
    this.postFormTarget.querySelector(".warning").classList.add("hidden");
    document.querySelector("#fade-out").classList.toggle("hidden");
  }

  submit_comment(e) {
    e.preventDefault();
    if (this.postCommentTarget.value) {
      const comment = this.postCommentTarget.value;
      const post_id = this.postCommentTarget.dataset.postId;
      const csrfToken = document.querySelector('meta[name="csrf-token"]').getAttribute("content");

      fetch("/comments", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": csrfToken
        },
        body: JSON.stringify({
          comment: {comment: comment, post_id: post_id}
        })
      }).then(res => {
        if (res.ok) {
          this.postCommentTarget.value = "";
          return
        }
        else {
          throw new Error("Failed to create comment");
        }
      }).catch(err => {
        console.error(err);
        alert("Something went wrong while creating the comment");
      });
    }
  }

  open_edit_post_form() {
    this.postFormTarget.classList.toggle("hidden");
    document.querySelector("#fade-out").classList.toggle("hidden");
  }

  close_edit_post_form() {
    this.postFormTarget.classList.toggle("hidden");
    this.postFormTarget.querySelector(".warning").classList.add("hidden");
    document.querySelector("#fade-out").classList.toggle("hidden");
  }

  submit_edit_post(e) {
    e.preventDefault();
    if (this.postTitleTarget.value) {
      const title = this.postTitleTarget.value;
      const text = this.postTextTarget.value;
      const post_id = this.postCommentTarget.dataset.postId;
      const csrfToken = document.querySelector('meta[name="csrf-token"]').getAttribute("content");

      fetch(`/posts/${post_id}`, {
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": csrfToken
        },
        body: JSON.stringify({
          post: {title: title, text: text}
        })
      }).then(res => {
        if (res.ok) {
          this.close_edit_post_form();
          return
        }
        else {
          throw new Error("Failed to edit comment");
        }
      }).catch(err => {
        console.error(err);
        alert("Something went wrong while editing the post");
      });
    }
    else {
      this.postFormTarget.querySelector(".warning").classList.remove("hidden");
      return
    }
  }
}
